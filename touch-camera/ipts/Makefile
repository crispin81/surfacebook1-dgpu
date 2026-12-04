# IPTS (touchscreen and pen) from linux-surface, built out of tree
obj-m += ipts.o
ipts-objs := cmd.o control.o eds1.o eds2.o hid.o main.o mei.o receiver.o resources.o thread.o

KDIR ?= /lib/modules/$(shell uname -r)/build

all:
	$(MAKE) -C $(KDIR) M=$(CURDIR) modules

clean:
	$(MAKE) -C $(KDIR) M=$(CURDIR) clean
