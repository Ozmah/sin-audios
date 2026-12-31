// Temporary Windows bridge pending https://github.com/anomalyco/blood/issues/214.
// Blood 0.0.26 rejects ui.desktop's external C translation unit on SDK 26100:
// wchar.h pulls in Clang intrinsics with inline assembly. Keep this first-party
// bridge limited to the same IFileOpenDialog operation. Do not patch the package
// cache or relax compiler checks. Remove this file and its manifest entries
// once a fixed ui.desktop passes an external Windows build and the picker checks
// in docs/development.md. Never fall back to manual path entry.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#define COBJMACROS
#include <windows.h>
#include <shobjidl.h>
#include <stdint.h>

// Called synchronously on the window thread. Return UTF-16 units excluding NUL,
// zero only on user cancellation, or -1 on error. Never retain caller memory.
int32_t sin_audios_pick_folder(uint16_t *out, uint32_t capacity, uint32_t spanish) {
    HWND owner = GetActiveWindow();
    if (!owner || !out || capacity < 2 || capacity > 32768) return -1;
    HRESULT hr = CoInitializeEx(NULL, COINIT_APARTMENTTHREADED | COINIT_DISABLE_OLE1DDE);
    if (FAILED(hr)) return -1;

    IFileOpenDialog *dialog = NULL;
    IShellItem *item = NULL;
    PWSTR path = NULL;
    FILEOPENDIALOGOPTIONS options = 0;
    int32_t result = -1;
    hr = CoCreateInstance(&CLSID_FileOpenDialog, NULL, CLSCTX_INPROC_SERVER,
                          &IID_IFileOpenDialog, (void **)&dialog);
    if (FAILED(hr) || !dialog) goto done;
    if (FAILED(IFileOpenDialog_GetOptions(dialog, &options))) goto done;
    options &= ~(FOS_ALLOWMULTISELECT | FOS_ALLNONSTORAGEITEMS);
    options |= FOS_PICKFOLDERS | FOS_FORCEFILESYSTEM | FOS_PATHMUSTEXIST |
               FOS_NOCHANGEDIR | FOS_DONTADDTORECENT;
    if (FAILED(IFileOpenDialog_SetOptions(dialog, options))) goto done;
    if (FAILED(IFileOpenDialog_SetTitle(dialog, spanish ? L"Elige la carpeta con tus audios" : L"Choose your audio folder"))) goto done;
    if (FAILED(IFileOpenDialog_SetOkButtonLabel(dialog, spanish ? L"Elegir carpeta" : L"Choose folder"))) goto done;

    hr = IFileOpenDialog_Show(dialog, owner);
    if (hr == HRESULT_FROM_WIN32(ERROR_CANCELLED)) {
        result = 0;
        goto done;
    }
    if (hr != S_OK) goto done;
    if (FAILED(IFileOpenDialog_GetResult(dialog, &item)) || !item) goto done;
    if (FAILED(IShellItem_GetDisplayName(item, SIGDN_FILESYSPATH, &path)) || !path) goto done;
    for (uint32_t i = 0; i < capacity; ++i) {
        out[i] = path[i];
        if (!path[i]) {
            if (i) result = (int32_t)i;
            break;
        }
    }
done:
    CoTaskMemFree(path);
    if (item) IShellItem_Release(item);
    if (dialog) IFileOpenDialog_Release(dialog);
    // Balance both S_OK and S_FALSE without releasing Blood's own STA reference.
    CoUninitialize();
    return result;
}
