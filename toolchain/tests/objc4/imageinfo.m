// SPDX-License-Identifier: Apache-2.0
// The objc_imageinfo entries of an image's object files hold for the image only together.
// This program says whether the runtime attached the class property of a category, which it
// does only for an image whose every object file was compiled to describe such properties. The
// test links it alone and with imageinfo_extra.c, whose entry says less.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <stdio.h>

@interface Thing : NSObject
@end
@implementation Thing
@end

@interface Thing (Counted)
@property (class, nonatomic, readonly) int count;
@property (nonatomic, readonly) int size;
@end
@implementation Thing (Counted)
+ (int)count { return 3; }
- (int)size { return 4; }
@end

int main(void)
{
    printf("instance property of the category: %s\n", class_getProperty([Thing class], "size") ? "found" : "absent");
    printf("class property of the category: %s\n", class_getProperty(object_getClass([Thing class]), "count") ? "found" : "absent");
    printf("methods: %d %d\n", [Thing count], [[[Thing alloc] init] size]);
    return 0;
}
