savedcmd_csrampoke.mod := printf '%s\n'   csrampoke.o | awk '!x[$$0]++ { print("./"$$0) }' > csrampoke.mod
