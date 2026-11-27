// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the test of toolchain/tests/test_objc_metadata.py: what
// classes.m defines. Classes.swift imports this file as its bridging header.

#import <objc/NSObject.h>

@protocol NMGreeting
- (int)greet;
@optional
- (int)wave;
@end

@interface NMRoot : NSObject
@property (nonatomic) int stored;
- (int)answer;
// Sent by Classes.swift alone: no Objective-C source names this selector in a message.
- (int)onlySwiftAsks;
+ (int)classAnswer;
@end

@interface NMPlain : NMRoot <NMGreeting>
@end

// Compiled by the importer's clang into the object file of Classes.swift.
static inline NMRoot *NMMakeRoot(void) { return [[NMRoot alloc] init]; }
