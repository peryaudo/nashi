// SPDX-License-Identifier: Apache-2.0
// The Objective-C half of the interop program of toolchain/tests/test_stdlib.py, compiled by
// the clang of the target with automatic reference counting.
#import "Interop.h"

Class objc_getClass(const char *name);
Class object_getClass(id object);
Class class_getSuperclass(Class aClass);
const char *class_getName(Class aClass);
SEL sel_registerName(const char *name);

// The selectors sent to objects of Swift, declared so that a message to `id` compiles.
@interface NSObject (STSentToSwift)
- (long)twice:(long)value;
@end

@implementation STCounter
- (instancetype)initWithCount:(long)count {
  self = [super init];
  if (self) _count = count;
  return self;
}
- (void)increment { _count += 1; }
- (long)add:(long)amount { _count += amount; return _count; }
- (STCounter *)absorb:(STCounter *)other { _count += other.count; return self; }
@end

@implementation STNamedCounter
- (long)nameLength { return 14; }
@end

static id held;

const char *STClassName(id object) { return class_getName(object_getClass(object)); }
const char *STSuperclassName(id object) { return class_getName(class_getSuperclass(object_getClass(object))); }
STBool STResponds(id object, const char *selector) { return [object respondsToSelector:sel_registerName(selector)]; }
STBool STConformsToNamed(id object) { return [object conformsToProtocol:@protocol(STNamed)]; }
STBool STIsEqual(id left, id right) { return [left isEqual:right]; }
unsigned long STHash(id object) { return [object hash]; }
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Warc-performSelector-leaks"
id STPerform(id object, const char *selector) { return [object performSelector:sel_registerName(selector)]; }
id STPerformWith(id object, const char *selector, id argument) {
  return [object performSelector:sel_registerName(selector) withObject:argument];
}
#pragma clang diagnostic pop
long STSendTwice(id object, long value) { return [object twice:value]; }
long STSendNameLength(id object) { return [(id<STNamed>)object nameLength]; }
id STMakeByName(const char *className) { return [[objc_getClass(className) alloc] init]; }
void STHold(id object) { held = object; }
id STHeld(void) { return held; }
void STDrop(void) { held = (id)0; }
