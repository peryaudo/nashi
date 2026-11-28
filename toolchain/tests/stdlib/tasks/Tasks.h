// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the tasks program of toolchain/tests/test_stdlib.py: the
// bridging header of main.swift, and the header of tasks.m. It includes nothing; the root class
// is declared by hand as in ../interop/Interop.h, from
// developer.apple.com/documentation/objectivec.

#pragma clang assume_nonnull begin

__attribute__((objc_root_class))
@interface NSObject {
  Class isa;
}
+ (instancetype)alloc;
+ (instancetype)new;
- (instancetype)init;
@end

// An object that counts how many of its kind are alive.
@interface TKTracked : NSObject
@property(nonatomic) long value;
@end
long TKLive(void);

// Makes a TKTracked and leaves it to the autorelease pool of the thread: it is alive until
// that pool is popped.
void TKLeaveInPool(void);

// A class of Objective-C whose method answers through a completion handler, on another
// thread, after the call has returned. Swift imports the method as `async`.
@interface TKWorker : NSObject
- (void)tripleOf:(long)value completionHandler:(void (^)(long result))completionHandler;
- (void)trackedWithValue:(long)value completionHandler:(void (^)(TKTracked *result))completionHandler;
@end

// Calls the Objective-C method that Swift makes of an `async` method of `object`,
// `squareOf:completionHandler:`, waits for the handler, and gives what it was handed; -1 when
// no handler ran within five seconds.
long TKCallSquare(id object, long value);

const char *TKClassName(id object);

#pragma clang assume_nonnull end
