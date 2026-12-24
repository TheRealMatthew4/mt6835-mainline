# MT6835 display work
- mt6835-ovl-kms.c: stage-1 KMS driver (kernel path drivers/gpu/drm/mediatek/, Kconfig DRM_MT6835_OVL_KMS=y, parent drivers/gpu/drm/Makefile needs `obj-$(CONFIG_DRM_MT6835_OVL_KMS) += mediatek/` because DRM_MEDIATEK=m).
- Needs DTS node display@14004000 (compatible vegas,mt6835-ovl-kms, GIC_SPI 306, memory-region = framebuffer_mem) and CONFIG_CMA_SIZE_MBYTES=160.
- Panel start-up data is not published here; the 7.4 port reads it from your own phone (`vegas/extract-panel.py` in mt6835-linux-7.4).
- Images: build/boot-mainline-v6.19-build48-kms.img (first), build49-kms2.img (prime-import reject + 160MB CMA, current).
