TARGET      = BOOTX64.EFI
BUILD       = ../build/boot
ARCH        = x86_64

CC          = $(ARCH)-w64-mingw32-gcc

EFIINC      = /usr/include/efi
ARCHINC     = $(EFIINC)/$(ARCH)

CFLAGS      = -I$(EFIINC) -I$(ARCHINC) -ffreestanding -mno-red-zone -Wall -DGNU_EFI_USE_MS_ABI
LDFLAGS     = -nostdlib -shared -Wl,-dll -Wl,--subsystem,10 -Wl,-e,efi_main

all: $(BUILD)/$(TARGET)

$(BUILD)/$(TARGET): boot.c
	$(CC) $(CFLAGS) $(LDFLAGS) $< -o $@

clean:
	rm -f $(BUILD)/$(TARGET)