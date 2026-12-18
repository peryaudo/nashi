// SPDX-License-Identifier: Apache-2.0
// The obsolete coder classes are present in the Objective-C runtime, as recorded
// in docs/spec/Foundation/TypeIndex.md. Their Swift declarations remain unresolved.
#import <Foundation/NSCoder.h>
#import "../Root/NashiUnimplemented.h"

@interface NSArchiver : NSCoder
@end

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-designated-initializers"
@implementation NSArchiver
- (instancetype)init {
    NASHI_UNIMPLEMENTED("NSArchiver.init");
}
@end

@interface NSUnarchiver : NSCoder
@end

@implementation NSUnarchiver
- (instancetype)init {
    NASHI_UNIMPLEMENTED("NSUnarchiver.init");
}
@end
#pragma clang diagnostic pop
