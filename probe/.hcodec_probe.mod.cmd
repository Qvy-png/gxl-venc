savedcmd_hcodec_probe.mod := printf '%s\n'   hcodec_probe.o | awk '!x[$$0]++ { print("./"$$0) }' > hcodec_probe.mod
