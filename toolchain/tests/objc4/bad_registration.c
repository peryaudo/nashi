// SPDX-License-Identifier: Apache-2.0
// An image whose objcrt.o is of another version of the registration format than the runtime:
// the runtime refuses it by name of the mismatch and reads nothing of it.

#include <stdint.h>
#include <stdio.h>

struct image { uint32_t version; uint32_t section_count; const void *dso; const void *sections[64]; };
void _objc_elf_register_image(const struct image *image);

static struct image image = { 99, 3, &image, { 0 } };

int main(void)
{
    printf("registering\n");
    fflush(stdout);
    _objc_elf_register_image(&image);
    printf("returned\n");
    return 0;
}
