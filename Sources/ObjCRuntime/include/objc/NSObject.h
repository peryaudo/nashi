// SPDX-License-Identifier: Apache-2.0
// The root class and the root protocol, declared from
// https://developer.apple.com/documentation/objectivec/nsobject-swift.class and
// https://developer.apple.com/documentation/objectivec/nsobjectprotocol: the members of the
// topics that are the root class's own (initializing a class; creating, copying and
// deallocating; identifying classes; testing functionality and conformance; methods;
// describing; forwarding; resolving; errors), with the nullability of their Swift
// declarations. A member for which the documentation states no Swift declaration is
// unavailable in Swift. The class is implemented by the runtime library (libobjc); what
// Foundation adds to it is declared in <Foundation/NSObject.h>.

#ifndef NASHI_OBJC_NSOBJECT_H
#define NASHI_OBJC_NSOBJECT_H

#if defined(__OBJC__)

#include <objc/objc.h>
#include <objc/NSObjCRuntime.h>

@class NSString, NSMethodSignature, NSInvocation, Protocol;
struct _NSZone;

@protocol NSObject

- (BOOL)isEqual:(nullable id)object;
@property (readonly) NSUInteger hash;

@property (readonly, nullable) Class superclass;
- (nonnull Class)class OBJC_SWIFT_UNAVAILABLE("use 'type(of:)' instead");
- (nonnull instancetype)self;

- (null_unspecified id)performSelector:(null_unspecified SEL)aSelector;
- (null_unspecified id)performSelector:(null_unspecified SEL)aSelector withObject:(null_unspecified id)object;
- (null_unspecified id)performSelector:(null_unspecified SEL)aSelector withObject:(null_unspecified id)object1 withObject:(null_unspecified id)object2;

- (BOOL)isProxy;

- (BOOL)isKindOfClass:(nonnull Class)aClass;
- (BOOL)isMemberOfClass:(nonnull Class)aClass;
- (BOOL)conformsToProtocol:(nonnull Protocol *)aProtocol;

- (BOOL)respondsToSelector:(null_unspecified SEL)aSelector;

- (nonnull instancetype)retain OBJC_ARC_UNAVAILABLE;
- (void)release OBJC_ARC_UNAVAILABLE;
- (nonnull instancetype)autorelease OBJC_ARC_UNAVAILABLE;
- (NSUInteger)retainCount OBJC_ARC_UNAVAILABLE;
- (null_unspecified struct _NSZone *)zone OBJC_ARC_UNAVAILABLE;

@property (readonly, copy, nonnull) NSString *description;
@optional
@property (readonly, copy, nonnull) NSString *debugDescription;

@end

OBJC_ROOT_CLASS
OBJC_VISIBLE
@interface NSObject <NSObject> {
    Class _Null_unspecified isa OBJC_ISA_AVAILABILITY;
}

+ (void)load;
+ (void)initialize;

- (nonnull instancetype)init NS_DESIGNATED_INITIALIZER;
+ (nonnull instancetype)new OBJC_SWIFT_UNAVAILABLE("use object initializers instead");
+ (nonnull instancetype)allocWithZone:(null_unspecified struct _NSZone *)zone OBJC_SWIFT_UNAVAILABLE("use object initializers instead");
+ (nonnull instancetype)alloc OBJC_SWIFT_UNAVAILABLE("use object initializers instead");
- (void)dealloc OBJC_SWIFT_UNAVAILABLE("use 'deinit' to define a de-initializer");

- (nonnull id)copy;
- (nonnull id)mutableCopy;
+ (nonnull id)copyWithZone:(null_unspecified struct _NSZone *)zone OBJC_ARC_UNAVAILABLE;
+ (nonnull id)mutableCopyWithZone:(null_unspecified struct _NSZone *)zone OBJC_ARC_UNAVAILABLE;

+ (nonnull Class)class OBJC_SWIFT_UNAVAILABLE("use 'self' instead");
+ (nullable Class)superclass;
+ (BOOL)isSubclassOfClass:(nonnull Class)aClass;

+ (BOOL)instancesRespondToSelector:(null_unspecified SEL)aSelector;
+ (BOOL)conformsToProtocol:(nonnull Protocol *)protocol;

- (null_unspecified IMP)methodForSelector:(null_unspecified SEL)aSelector;
+ (null_unspecified IMP)instanceMethodForSelector:(null_unspecified SEL)aSelector;
- (null_unspecified NSMethodSignature *)methodSignatureForSelector:(null_unspecified SEL)aSelector OBJC_SWIFT_UNAVAILABLE("");
+ (null_unspecified NSMethodSignature *)instanceMethodSignatureForSelector:(null_unspecified SEL)aSelector OBJC_SWIFT_UNAVAILABLE("");

+ (nonnull NSString *)description;
+ (nonnull NSString *)debugDescription;
+ (NSUInteger)hash;

- (nullable id)forwardingTargetForSelector:(null_unspecified SEL)aSelector;
- (void)forwardInvocation:(null_unspecified NSInvocation *)anInvocation OBJC_SWIFT_UNAVAILABLE("");

+ (BOOL)resolveClassMethod:(null_unspecified SEL)sel;
+ (BOOL)resolveInstanceMethod:(null_unspecified SEL)sel;

- (void)doesNotRecognizeSelector:(null_unspecified SEL)aSelector;

@end

#if defined(NASHI_FOUNDATION_BUNDLE_INITIALIZER) || defined(NASHI_NSOBJECT_IMPLEMENTATION)
typedef NSObject * _Nonnull (*NashiObjectInitializer)(void * _Nonnull context, NSObject * _Nonnull receiver);
OBJC_EXTERN OBJC_VISIBLE void _NashiPrepareObjectInitializer(void * _Nonnull context, NashiObjectInitializer _Nonnull resolve);
#endif


#endif

#endif
