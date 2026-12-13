// SPDX-License-Identifier: Apache-2.0
#import <Foundation/Foundation.h>

// Both ivar spellings in KVC M0, with no accessors.
@interface Relationships : NSObject {
    NSMutableArray *_items;
    NSMutableSet *tags;
    id _ordered;
}
@end
