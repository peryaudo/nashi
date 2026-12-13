// SPDX-License-Identifier: Apache-2.0
// For blocks_host.c, reserve a block class name before the Blocks runtime loads.

#include <objc/NSObject.h>

@interface BLOCK_CLASS_NAME : NSObject
@end
@implementation BLOCK_CLASS_NAME
@end
