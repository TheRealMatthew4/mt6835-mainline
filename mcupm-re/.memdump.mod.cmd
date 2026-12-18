savedcmd_memdump.mod := printf '%s\n'   memdump.o | awk '!x[$$0]++ { print("./"$$0) }' > memdump.mod
