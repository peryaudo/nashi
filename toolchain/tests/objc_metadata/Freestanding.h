// SPDX-License-Identifier: Apache-2.0
// Objective-C declarations that include nothing, so that they compile for an architecture
// whose C library this machine does not have. Freestanding.swift imports them, freestanding.m
// defines them; toolchain/tests/test_objc_metadata.py reads the object files and runs neither.

__attribute__((objc_root_class))
@interface NMBase
+ (instancetype)alloc;
- (instancetype)init;
- (int)value;
@end

@protocol NMMarking
- (int)mark;
@end

static inline NMBase *NMMakeBase(void) { return [[NMBase alloc] init]; }
