savedcmd_amvenc_avc_gxl.mod := printf '%s\n'   encoder.o compat.o venc_v4l2.o | awk '!x[$$0]++ { print("./"$$0) }' > amvenc_avc_gxl.mod
