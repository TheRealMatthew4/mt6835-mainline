savedcmd_vegas_cpuoc.mod := printf '%s\n'   vegas_cpuoc.o | awk '!x[$$0]++ { print("./"$$0) }' > vegas_cpuoc.mod
