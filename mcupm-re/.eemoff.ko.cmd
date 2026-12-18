savedcmd_eemoff.ko := ld.lld -r -EL  -maarch64elf -z norelro -z noexecstack --build-id=sha1  -T $HOME/mt6835-mainline/build-v619/scripts/module.lds -o eemoff.ko eemoff.o eemoff.mod.o .module-common.o
