/*
 * String8 path helpers that A17 libutils dropped. The Nougat MTK camera
 * blobs (libcam.camadapter, libcam.client) still call them.
 */
#include <string.h>
#include <utils/String8.h>

using android::String8;

// String8 String8::getBasePath() const: the path without its extension.
// On ARM the String8 return slot is r0 and `this` is r1, the same as a free
// function taking `self` as its only argument.
String8 shim_String8_getBasePath(const String8* self)
        __asm__("_ZNK7android7String811getBasePathEv");
String8 shim_String8_getBasePath(const String8* self) {
    const char* str = self->c_str();
    const char* lastSlash = strrchr(str, '/');
    const char* lastDot = strrchr(lastSlash ? lastSlash + 1 : str, '.');
    if (lastDot == nullptr) return String8(*self);
    return String8(str, lastDot - str);
}

// void String8::setPathName(const char* name): set, dropping one trailing '/'.
void shim_String8_setPathName(String8* self, const char* name)
        __asm__("_ZN7android7String811setPathNameEPKc");
void shim_String8_setPathName(String8* self, const char* name) {
    size_t len = strlen(name);
    if (len > 0 && name[len - 1] == '/') len--;
    self->setTo(name, len);
}
