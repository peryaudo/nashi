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
* objcrt.h
* What an ELF image tells the runtime about itself.
*
* An ELF image has no dyld to announce it and no load commands to find
* its sections by. objcrt.c is linked into every image that holds
* Objective-C metadata; it describes the image's metadata sections with
* the __start_/__stop_ symbols the linker defines for them and registers
* the description from a constructor.
*
* The section names are the Mach-O ones without the leading "__", which
* is how the compiler names them for ELF.
**********************************************************************/

#ifndef _OBJC_ELF_OBJCRT_H_
#define _OBJC_ELF_OBJCRT_H_

#include <stddef.h>
#include <stdint.h>

#define OBJC_ELF_IMAGE_VERSION 1

/* X(kind, section name) in the order of struct objc_elf_image::sections. */
#define OBJC_ELF_SECTIONS(X)                    \
    X(image_info,          objc_imageinfo)      \
    X(sel_refs,            objc_selrefs)        \
    X(msg_refs,            objc_msgrefs)        \
    X(class_refs,          objc_classrefs)      \
    X(super_refs,          objc_superrefs)      \
    X(protocol_refs,       objc_protorefs)      \
    X(class_list,          objc_classlist)      \
    X(non_lazy_class_list, objc_nlclslist)      \
    X(stub_list,           objc_stublist)       \
    X(category_list,       objc_catlist)        \
    X(category_list2,      objc_catlist2)       \
    X(non_lazy_category_list, objc_nlcatlist)   \
    X(protocol_list,       objc_protolist)      \
    X(fork_ok,             objc_fork_ok)        \
    X(raw_isa,             objc_rawisa)

enum objc_elf_section_kind {
#define X(kind, name) objc_elf_section_##kind,
    OBJC_ELF_SECTIONS(X)
#undef X
    objc_elf_section_count
};

struct objc_elf_section {
    const void *start;
    const void *stop;
};

struct objc_elf_image {
    uint32_t version;        /* OBJC_ELF_IMAGE_VERSION */
    uint32_t section_count;  /* objc_elf_section_count of the image */
    const void *dso;         /* an address inside the image */
    struct objc_elf_section sections[objc_elf_section_count];
};

#ifdef __cplusplus
extern "C" {
#endif

/* Registers one image: reads its metadata and calls its +load methods.
 * The description must stay valid for the life of the process. */
__attribute__((visibility("default")))
void _objc_elf_register_image(const struct objc_elf_image *image);

#ifdef __cplusplus
}
#endif

#endif
