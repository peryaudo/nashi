// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the test of toolchain/tests/test_objc_metadata.py: the classes that
// Classes.h declares, and on top of the classes of Classes.swift a category, a subclass with
// an instance variable, and a class that adopts the protocol Swift declares.

#import "SwiftClasses.h"

@implementation NMRoot
- (int)answer { return 42; }
- (int)onlySwiftAsks { return 11; }
+ (int)classAnswer { return 7; }
@end

@implementation NMPlain
- (int)greet { return 1; }
@end

@implementation NMNamed (FromObjC)
- (int)fromCategory { return 5 + [self greet]; }
@end

@implementation NMSub
- (int)answer { return 100 + [super answer]; }
- (int)superAnswer { return 200 + [super superAnswer]; }
@end

@implementation NMCounter
- (int)countUp { return 3; }
@end
