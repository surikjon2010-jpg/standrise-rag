#import <Foundation/Foundation.h>
#include <mach-o/dyld.h>
#include <substrate.h>

#define OFF_SETVISIBLE      0x5F145F8

uintptr_t getRealOffset(uintptr_t offset) {
    for (uint32_t i = 0; i < _dyld_image_count(); i++) {
        const char* name = _dyld_get_image_name(i);
        if (name && strstr(name, "UnityFramework")) {
            return (uintptr_t)_dyld_get_image_header(i) + offset;
        }
    }
    return 0;
}

void (*orig_SetVisible)(void* instance, int camp, bool bVisible, bool forceSync);
void my_SetVisible(void* instance, int camp, bool bVisible, bool forceSync) {
    if (instance != nullptr) bVisible = true; 
    orig_SetVisible(instance, camp, bVisible, forceSync);
}

__attribute__((constructor))
static void init() {
    uintptr_t addr = getRealOffset(OFF_SETVISIBLE);
    if (addr) MSHookFunction((void*)addr, (void*)my_SetVisible, (void**)&orig_SetVisible);
}
