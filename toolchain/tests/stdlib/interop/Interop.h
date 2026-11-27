// SPDX-License-Identifier: Apache-2.0
// The Objective-C declarations of the interop program of toolchain/tests/test_stdlib.py: the
// bridging header of main.swift, and the header of helpers.m. It includes nothing. What the
// program uses of the root class and of the runtime's functions is declared here by hand, as
// developer.apple.com/documentation/objectivec documents it, so that the program needs no
// header on a search path: the kept compilers have none of the runtime's.

typedef _Bool STBool;

__attribute__((objc_root_class))
@interface NSObject {
  Class isa;
}
+ (instancetype)alloc;
+ (instancetype)new;
- (instancetype)init;
- (Class)class;
- (STBool)isEqual:(id)object;
- (unsigned long)hash;
- (STBool)respondsToSelector:(SEL)selector;
- (STBool)isKindOfClass:(Class)aClass;
- (STBool)conformsToProtocol:(Protocol *)protocol;
- (id)performSelector:(SEL)selector;
- (id)performSelector:(SEL)selector withObject:(id)object;
@end

@protocol STNamed
- (long)nameLength;
@end

// A class written in Objective-C, used from Swift.
@interface STCounter : NSObject
@property(nonatomic) long count;
- (instancetype)initWithCount:(long)count;
- (void)increment;
- (long)add:(long)amount;
- (STCounter *)absorb:(STCounter *)other;
@end

@interface STNamedCounter : STCounter <STNamed>
@end

// The autorelease pool, as the compiler itself calls it for `@autoreleasepool`.
void *objc_autoreleasePoolPush(void);
void objc_autoreleasePoolPop(void *pool);

// What helpers.m sends to objects that Swift made. Each is a message or a call of the
// Objective-C runtime; none knows the class of its argument.
const char *STClassName(id object);
const char *STSuperclassName(id object);
STBool STResponds(id object, const char *selector);
STBool STConformsToNamed(id object);
STBool STIsEqual(id left, id right);
unsigned long STHash(id object);
id STPerform(id object, const char *selector);
id STPerformWith(id object, const char *selector, id argument);
long STSendTwice(id object, long value);
long STSendNameLength(id object);
id STMakeByName(const char *className);
void STHold(id object);
id STHeld(void);
void STDrop(void);
