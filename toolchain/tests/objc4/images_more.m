// SPDX-License-Identifier: Apache-2.0
// A second object file of the program of the image tests (images.m): its classes belong to
// the same image as those of the first.

#include "imagelib.h"

@interface MoreClass : NSObject
+ (int)more;
@end
@implementation MoreClass
+ (void)load { image_event("main:MoreClass"); }
+ (int)more { return 64; }
@end

@interface LibBase (MoreCategory)
- (int)moreExtra;
@end
@implementation LibBase (MoreCategory)
- (int)moreExtra { return [self a] + 7; }
@end

Protocol *more_shared_protocol(void) { return @protocol(Shared); }
