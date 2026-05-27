#include <efi.h>
#include <efilib.h>

EFI_STATUS EFIAPI efi_main(EFI_HANDLE ImageHandle, EFI_SYSTEM_TABLE* SystemTable) {
    SIMPLE_TEXT_OUTPUT_INTERFACE* ConOut = SystemTable->ConOut;
    SIMPLE_INPUT_INTERFACE* ConIn = SystemTable->ConIn;
    EFI_BOOT_SERVICES* BootServices = SystemTable->BootServices;

    ConOut->ClearScreen(ConOut);
    ConOut->OutputString(ConOut, L"Booting OpenOS v0.0.1...\r\n");

    UINTN EventIndex;
    BootServices->WaitForEvent(1, &ConIn->WaitForKey, &EventIndex);

    EFI_INPUT_KEY Key;
    ConIn->ReadKeyStroke(ConIn, &Key);

    return EFI_SUCCESS;
}