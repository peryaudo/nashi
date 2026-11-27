// SPDX-License-Identifier: Apache-2.0
// The image the image tests (images.m) load with dlopen(): a subclass of the library's class,
// and categories on a class of the program that is already in use.

#include "imagelib.h"

@interface Host : NSObject
- (int)hostValue;
@end

@interface Plugin : LibBase
- (int)pluginValue;
@end
@implementation Plugin
+ (void)load { image_event("plugin:Plugin"); }
- (int)describe { return [super describe] + 2000; }
- (int)pluginValue { return 300 + [self libAnswer]; }
@end

@interface Host (FromPlugin)
- (int)fromPlugin;
@end
@implementation Host (FromPlugin)
+ (void)load { image_event("plugin:Host(FromPlugin)"); }
- (int)fromPlugin { return [self hostValue] + 1; }
// Replaces the program's own method.
- (int)replaceable { return 2; }
@end
