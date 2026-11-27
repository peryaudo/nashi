/*
 * Copyright (c) 2026 the Nashi project.
 *
 * @APPLE_LICENSE_HEADER_START@
 * 
 * This file contains Original Code and/or Modifications of Original Code
 * as defined in and that are subject to the Apple Public Source License
 * Version 2.0 (the 'License'). You may not use this file except in
 * compliance with the License. Please obtain a copy of the License at
 * http://www.opensource.apple.com/apsl/ and read it before using this
 * file.
 * 
 * The Original Code and all software distributed under the License are
 * distributed on an 'AS IS' basis, WITHOUT WARRANTY OF ANY KIND, EITHER
 * EXPRESS OR IMPLIED, AND APPLE HEREBY DISCLAIMS ALL SUCH WARRANTIES,
 * INCLUDING WITHOUT LIMITATION, ANY WARRANTIES OF MERCHANTABILITY,
 * FITNESS FOR A PARTICULAR PURPOSE, QUIET ENJOYMENT OR NON-INFRINGEMENT.
 * Please see the License for the specific language governing rights and
 * limitations under the License.
 * 
 * @APPLE_LICENSE_HEADER_END@
 */

/***********************************************************************
* objcrt.c
* Linked into every ELF image that holds Objective-C metadata; see
* objcrt.h.
**********************************************************************/

#include "objcrt.h"

#define X(kind, name)                                                       \
    extern const char __start_##name[]                                      \
        __attribute__((weak, visibility("hidden")));                        \
    extern const char __stop_##name[]                                       \
        __attribute__((weak, visibility("hidden")));
OBJC_ELF_SECTIONS(X)
#undef X

static struct objc_elf_image image = {
    OBJC_ELF_IMAGE_VERSION,
    objc_elf_section_count,
    &image,
    {
#define X(kind, name) { __start_##name, __stop_##name },
        OBJC_ELF_SECTIONS(X)
#undef X
    },
};

/* Before the image's other constructors, as on Darwin, where an image's
 * classes are registered before any of its initializers run. */
__attribute__((constructor(101), used))
static void objc_elf_image_init(void)
{
    _objc_elf_register_image(&image);
}
