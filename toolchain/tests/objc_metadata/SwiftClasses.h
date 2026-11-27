// SPDX-License-Identifier: Apache-2.0
// What Classes.swift defines, declared by hand for the Objective-C sources of the test (the
// compiler's generated header needs the standard library the target does not have yet).
// The class Classes.swift leaves its mangled name has no declaration: the test asks the runtime.

#import "Classes.h"

@protocol NMCounting
- (int)countUp;
@end

@interface NMNamed : NMRoot <NMGreeting>
@property (nonatomic, strong) NMRoot *other;
- (int)superAnswer;
- (NMRoot *)make;
- (NMRoot *)makeInline;
- (int)ask:(id<NMGreeting>)greeter;
- (int)askOnlySwift:(NMRoot *)root;
@end

@interface NMRoot (FromSwift) <NMCounting>
- (int)fromExtension;
@end

// Defined in classes.m on top of the Swift class.
@interface NMNamed (FromObjC)
- (int)fromCategory;
@end

@interface NMSub : NMNamed {
@public
    long extra;
}
@end

@interface NMCounter : NSObject <NMCounting>
@end
