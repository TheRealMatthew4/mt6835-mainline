// SPDX-License-Identifier: GPL-2.0
/* debugfs/vegas-cmdq/cmd: "w ADDR VAL [MASK]" (hex, 32-bit phys addr) runs a CMDQ packet that writes it; result in /status */
#include <linux/debugfs.h>
#include <linux/arm-smccc.h>
#include <linux/completion.h>
#include <linux/dma-mapping.h>
#include <linux/io.h>
#include <linux/mailbox_client.h>
#include <linux/mailbox_controller.h>
#include <linux/mailbox/mtk-cmdq-mailbox.h>
#include <linux/module.h>
#include <linux/platform_device.h>
#include <linux/pm_runtime.h>
#include <linux/soc/mediatek/mtk-cmdq.h>
#include <linux/uaccess.h>

static struct cmdq_client *clt;
static struct dentry *dir;
static struct completion done;
static int last_sta = -999;
static struct device *gdev;

static void cb(struct mbox_client *cl, void *mssg)
{
	struct cmdq_cb_data *d = mssg;

	last_sta = d ? d->sta : -1;
	complete(&done);
}

static ssize_t cmd_write(struct file *f, const char __user *u, size_t n, loff_t *o)
{
	char b[96] = {};
	char op;
	unsigned int addr, val, mask = 0;
	int cnt, ret;
	struct cmdq_pkt pkt;

	if (n >= sizeof(b) || copy_from_user(b, u, n))
		return -EINVAL;
	cnt = sscanf(b, "%c %x %x %x", &op, &addr, &val, &mask);
	if (cnt < 1 || (op != 'w' && op != 'e' && op != 'a' && op != '2' && op != 't' && op != 'm' && op != 'c' && op != 's'))
		return -EINVAL;
	if (op == 'w' && cnt < 3)
		return -EINVAL;
	if (op == 's') {
		struct arm_smccc_res res;
		arm_smccc_smc(addr, cnt >= 3 ? val : 0, cnt >= 4 ? mask : 0, 0, 0, 0, 0, 0, &res);
		dev_info(gdev, "smc %x(%x,%x): %lx %lx %lx %lx\n", addr, cnt >= 3 ? val : 0, cnt >= 4 ? mask : 0, res.a0, res.a1, res.a2, res.a3);
		return n;
	}
	if (op == 'm') {
		struct arm_smccc_res res;
		arm_smccc_smc(0xbb00ffa4, 0, 0, 0, 0, 0, 0, 0, &res);
		dev_info(gdev, "hypmmu ffa4: %lx %lx %lx\n", res.a0, res.a1, res.a2);
		arm_smccc_smc(0xbb00ffa5, 0xc8000000ULL >> 12, 0xcc000000ULL >> 12,
			      cnt >= 2 ? addr : 0, 0, 0, 0, 0, &res);
		dev_info(gdev, "hypmmu ffa5: %lx %lx %lx\n", res.a0, res.a1, res.a2);
		arm_smccc_smc(0xbb00ffa6, 0xc8000000ULL, 0, 0, 0, 0, 0, 0, &res);
		dev_info(gdev, "hypmmu ffa6: %lx %lx %lx\n", res.a0, res.a1, res.a2);
		return n;
	}
	if (op == 'c') {
		void *v = memremap(0xc8000000, PAGE_SIZE, MEMREMAP_WC);
		if (!v) return -ENOMEM;
		ret = cmdq_pkt_create(clt, &pkt, PAGE_SIZE);
		if (ret) { memunmap(v); return ret; }
		if (cnt >= 3) {
			cmdq_pkt_assign(&pkt, 0, CMDQ_ADDR_HIGH(addr));
			cmdq_pkt_write_s_value(&pkt, 0, CMDQ_ADDR_LOW(addr), val);
		}
		cmdq_pkt_eoc(&pkt);
		cmdq_pkt_eoc(&pkt);
		memcpy(v, pkt.va_base, pkt.cmd_buf_size);
		wmb();
		memunmap(v);
		dma_unmap_single(clt->chan->mbox->dev, pkt.pa_base, pkt.buf_size, DMA_TO_DEVICE);
		kfree(pkt.va_base);
		pkt.va_base = NULL;
		pkt.pa_base = 0xc8000000;
		reinit_completion(&done);
		last_sta = -999;
		ret = mbox_send_message(clt->chan, &pkt);
		if (ret >= 0) {
			mbox_client_txdone(clt->chan, 0);
			wait_for_completion_timeout(&done, msecs_to_jiffies(2000));
		}
		return n;
	}
	ret = cmdq_pkt_create(clt, &pkt, PAGE_SIZE);
	if (ret)
		return ret;
	if (op == 't') {
		struct page *pg[64];
		int i, hit = -1;
		for (i = 0; i < 64; i++) {
			pg[i] = alloc_page(GFP_KERNEL | GFP_DMA32);
			if (!pg[i]) break;
			if (page_to_phys(pg[i]) < 0x80000000ULL && hit < 0)
				hit = i;
		}
		if (hit >= 0) {
			dma_unmap_single(clt->chan->mbox->dev, pkt.pa_base, pkt.buf_size, DMA_TO_DEVICE);
			kfree(pkt.va_base);
			pkt.va_base = page_address(pg[hit]);
			pkt.pa_base = dma_map_single(clt->chan->mbox->dev, pkt.va_base, PAGE_SIZE, DMA_TO_DEVICE);
			cmdq_pkt_eoc(&pkt);
			cmdq_pkt_eoc(&pkt);
			dma_sync_single_for_device(clt->chan->mbox->dev, pkt.pa_base, pkt.cmd_buf_size, DMA_TO_DEVICE);
			dev_info(gdev, "send op=t pa=%pad sz=%zu\n", &pkt.pa_base, pkt.cmd_buf_size);
			reinit_completion(&done);
			last_sta = -999;
			ret = mbox_send_message(clt->chan, &pkt);
			if (ret >= 0) {
				mbox_client_txdone(clt->chan, 0);
				wait_for_completion_timeout(&done, msecs_to_jiffies(2000));
			}
			dma_unmap_single(clt->chan->mbox->dev, pkt.pa_base, PAGE_SIZE, DMA_TO_DEVICE);
		} else {
			dev_info(gdev, "no <2GB page found\n");
		}
		for (i--; i >= 0; i--)
			__free_page(pg[i]);
		return n;
	}
	if (op == '2') {
		cmdq_pkt_eoc(&pkt);
	} else if (op == 'a') {
		cmdq_pkt_assign(&pkt, 0, cnt >= 2 ? addr : 0x1a09);
	} else if (op == 'w') {
		cmdq_pkt_assign(&pkt, 0, CMDQ_ADDR_HIGH(addr));
		if (cnt == 4)
			cmdq_pkt_write_s_mask_value(&pkt, 0, CMDQ_ADDR_LOW(addr), val, mask);
		else
			cmdq_pkt_write_s_value(&pkt, 0, CMDQ_ADDR_LOW(addr), val);
	}
	cmdq_pkt_eoc(&pkt);
	dma_sync_single_for_device(clt->chan->mbox->dev, pkt.pa_base,
				   pkt.cmd_buf_size, DMA_TO_DEVICE);
	dev_info(gdev, "send op=%c pa=%pad sz=%zu\n", op, &pkt.pa_base, pkt.cmd_buf_size);
	reinit_completion(&done);
	last_sta = -999;
	ret = mbox_send_message(clt->chan, &pkt);
	if (ret < 0) {
		cmdq_pkt_destroy(clt, &pkt);
		return ret;
	}
	mbox_client_txdone(clt->chan, 0);
	if (!wait_for_completion_timeout(&done, msecs_to_jiffies(2000))) {
		dev_err(gdev, "cmdq timeout\n");
		last_sta = -110;
		/* leave pkt allocated: GCE may still fetch it */
		return n;
	}
	cmdq_pkt_destroy(clt, &pkt);
	return n;
}

static int status_show(struct seq_file *s, void *v)
{
	seq_printf(s, "%d\n", last_sta);
	return 0;
}
DEFINE_SHOW_ATTRIBUTE(status);

static const struct file_operations cmd_fops = { .write = cmd_write, .owner = THIS_MODULE };

static int vt_probe(struct platform_device *pdev)
{
	gdev = &pdev->dev;
	init_completion(&done);
	clt = cmdq_mbox_create(&pdev->dev, 0);
	if (IS_ERR(clt))
		return PTR_ERR(clt);
	pm_runtime_get_sync(clt->chan->mbox->dev);
	clt->client.rx_callback = cb;
	dir = debugfs_create_dir("vegas-cmdq", NULL);
	debugfs_create_file("cmd", 0200, dir, NULL, &cmd_fops);
	debugfs_create_file("status", 0400, dir, NULL, &status_fops);
	dev_info(&pdev->dev, "cmdq test ready\n");
	return 0;
}

static void vt_remove(struct platform_device *pdev)
{
	debugfs_remove_recursive(dir);
	pm_runtime_put_sync(clt->chan->mbox->dev);
	mbox_free_channel(clt->chan);
	kfree(clt);
}

static const struct of_device_id vt_ids[] = { { .compatible = "vegas,cmdq-test" }, {} };
MODULE_DEVICE_TABLE(of, vt_ids);
static struct platform_driver vt_drv = {
	.probe = vt_probe, .remove = vt_remove,
	.driver = { .name = "vegas-cmdq-test", .of_match_table = vt_ids },
};
module_platform_driver(vt_drv);
MODULE_LICENSE("GPL");
