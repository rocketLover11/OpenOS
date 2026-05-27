BUILD_DIR   := $(CURDIR)/build
BOOT_DIR    := $(CURDIR)/boot
ISO_ROOT    := $(BUILD_DIR)/iso_root

BOOT_EFI    := $(BUILD_DIR)/boot/BOOTX64.EFI
OUT_ISO     := $(BUILD_DIR)/openos.iso
EFI_IMG     := $(BUILD_DIR)/efiboot.img

.PHONY: all boot system_dir run run-iso clean

all: system_dir boot
	@echo "=== Assembling UEFI Directory Structure ==="
	mkdir -p $(ISO_ROOT)/EFI/BOOT
	cp $(BOOT_EFI) $(ISO_ROOT)/EFI/BOOT/BOOTX64.EFI

	@echo "=== Creating EFI Boot Image ==="
	dd if=/dev/zero of=$(EFI_IMG) bs=1k count=1440
	mformat -i $(EFI_IMG) -v "EFI" ::
	mmd -i $(EFI_IMG) ::/EFI
	mmd -i $(EFI_IMG) ::/EFI/BOOT
	mcopy -i $(EFI_IMG) $(BOOT_EFI) ::/EFI/BOOT/BOOTX64.EFI

	@echo "=== Creating Bootable ISO ==="
	cp $(EFI_IMG) $(ISO_ROOT)/efiboot.img
	xorriso -as mkisofs -R -J -v \
		-input-charset utf-8 \
		-e efiboot.img \
		-no-emul-boot \
		-o $(OUT_ISO) \
		-V "OPENOS" \
		$(ISO_ROOT)
    
	@echo "=== Success! ISO built at: $(OUT_ISO) ==="

system_dir:
	@mkdir -p $(BUILD_DIR)
	@mkdir -p $(BUILD_DIR)/boot   # FIX: Creates the subfolder so MinGW doesn't crash!

boot:
	$(MAKE) -C $(BOOT_DIR)

run: all
	qemu-system-x86_64 -bios /usr/share/ovmf/OVMF.fd -net none -drive file=fat:rw:$(ISO_ROOT),format=raw

run-iso: all
	@echo "=== Launching QEMU with ISO ==="
	qemu-system-x86_64 -bios /usr/share/ovmf/OVMF.fd -net none -cdrom $(OUT_ISO)

clean:
	$(MAKE) -C $(BOOT_DIR) clean
	rm -rf $(BUILD_DIR)
	rm -rf $(ISO_ROOT)