// SPDX-License-Identifier: Apache-2.0
// Acceptance test 2 (PROMPT.md §9.1 M2): the class written in Objective-C that Swift calls.
#import <Foundation/Foundation.h>

@interface NAObjCCounter : NSObject

@property (nonatomic, readonly) NSInteger total;

- (nonnull instancetype)initWithStart:(NSInteger)start;
- (void)add:(NSInteger)amount;

/// Creates the Swift class of this test and returns what its `doubled:` answers for `total`.
- (NSInteger)totalDoubledBySwift;

@end
