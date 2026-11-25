// SPDX-License-Identifier: Apache-2.0
// Acceptance test 2 (PROMPT.md §9.1 M2): Objective-C code that is called from Swift and that
// calls a Swift class through the header the Swift compiler generates for the module.
#import "NAObjCCounter.h"
#import "Interop-Swift.h"

@implementation NAObjCCounter

- (instancetype)initWithStart:(NSInteger)start {
    self = [super init];
    if (self) {
        _total = start;
    }
    return self;
}

- (void)add:(NSInteger)amount {
    _total += amount;
}

- (NSInteger)totalDoubledBySwift {
    NASwiftDoubler *doubler = [[NASwiftDoubler alloc] init];
    return [doubler doubled:_total];
}

@end
