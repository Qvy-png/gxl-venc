# SPDX-License-Identifier: GPL-2.0
obj-m += amvenc_avc_gxl.o
amvenc_avc_gxl-objs := encoder.o compat.o venc_v4l2.o

KDIR ?= /lib/modules/$(shell uname -r)/build

all:
	$(MAKE) -C $(KDIR) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- M=$(PWD) modules
clean:
	$(MAKE) -C $(KDIR) ARCH=arm64 CROSS_COMPILE=aarch64-linux-gnu- M=$(PWD) clean
