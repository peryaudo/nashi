// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the program Alone: the bridging header of main.swift and
// the header of alone.m. Nothing of Foundation is included.

#import <objc/NSObject.h>
#import <objc/runtime.h>

// A class that answers `answer`.
@interface OAAnswerer : NSObject
- (long)answer;
@end

// Has no method `answer` and names `target` for every message it has no method for.
@interface OAProxy : NSObject
@property (nonatomic, strong, nullable) id target;
@property (nonatomic) long asked;
@end

// Sends `answer` to the receiver.
long OASendAnswer(id _Nonnull receiver);

// Each ends the process at a member that is unimplemented.
void OAReach(const char * _Nonnull what);
