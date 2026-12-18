savedcmd_eemoff.mod := printf '%s\n'   eemoff.o | awk '!x[$$0]++ { print("./"$$0) }' > eemoff.mod
