// SPDX-License-Identifier: Apache-2.0
// The functions that send a message, declared from
// https://developer.apple.com/documentation/objectivec/objc_msgsend,
// https://developer.apple.com/documentation/objectivec/objc_msgsendsuper,
// https://developer.apple.com/documentation/objectivec/method_invoke,
// https://developer.apple.com/documentation/objectivec/objc_super-swift.struct and
// https://developer.apple.com/documentation/objectivec/objc_super-c.macro.
// Each page declares its function without parameters: a caller casts the function to the type
// of the method it calls. With the older prototypes (OBJC_OLD_DISPATCH_PROTOTYPES,
// <objc/objc-api.h>) the functions have the parameters the pages list and can be called as
// they are; they are then variadic, which Swift cannot call: the pages state no Swift
// declaration. The variants for structure and floating-point results are on iOS for x86_64
// alone (https://developer.apple.com/documentation/objectivec/objc_msgsend_stret,
// https://developer.apple.com/documentation/objectivec/objc_msgsendsuper_stret,
// https://developer.apple.com/documentation/objectivec/objc_msgsend_fpret,
// https://developer.apple.com/documentation/objectivec/method_invoke_stret) and are declared
// for it: a structure result in memory comes with its address before the receiver, and a long
// double result in the x87 register.

#ifndef NASHI_OBJC_MESSAGE_H
#define NASHI_OBJC_MESSAGE_H

#include <objc/objc.h>
#include <objc/runtime.h>

// The receiver of a message to super and the superclass that answers it. The page of the
// structure lists the two fields in this order, and their pages,
// https://developer.apple.com/documentation/objectivec/objc_super-swift.struct/receiver and
// https://developer.apple.com/documentation/objectivec/objc_super-swift.struct/super_class,
// declare them `id receiver;` and `Class super_class;`. Swift has them there as
// Unmanaged<AnyObject> and AnyClass: neither is optional, so neither is null, and neither field
// owns what it points to, written here as every declaration of these headers is, behind the
// type. OBJC_SUPER is declared as its page declares it, without a value.
struct objc_super {
    id _Nonnull __unsafe_unretained receiver;
    Class _Nonnull __unsafe_unretained super_class;
};
#define OBJC_SUPER

#if OBJC_OLD_DISPATCH_PROTOTYPES
OBJC_EXPORT id _Nullable objc_msgSend(id _Nullable self, SEL _Nonnull op, ...);  // iOS 2.0
OBJC_EXPORT id _Nullable objc_msgSendSuper(struct objc_super * _Nonnull super, SEL _Nonnull op, ...);  // iOS 2.0
OBJC_EXPORT id _Nullable method_invoke(id _Nullable receiver, Method _Nonnull m, ...);  // iOS 2.0
#if defined(__x86_64__)
OBJC_EXPORT void objc_msgSend_stret(id _Nullable self, SEL _Nonnull op, ...);  // iOS 2.0
OBJC_EXPORT void objc_msgSendSuper_stret(struct objc_super * _Nonnull super, SEL _Nonnull op, ...);  // iOS 2.0
OBJC_EXPORT long double objc_msgSend_fpret(id _Nullable self, SEL _Nonnull op, ...);  // iOS 2.0
OBJC_EXPORT void method_invoke_stret(id _Nullable receiver, Method _Nonnull m, ...);  // iOS 2.0
#endif
#else
OBJC_EXPORT void objc_msgSend(void);  // iOS 2.0
OBJC_EXPORT void objc_msgSendSuper(void);  // iOS 2.0
OBJC_EXPORT void method_invoke(void);  // iOS 2.0
#if defined(__x86_64__)
OBJC_EXPORT void objc_msgSend_stret(void);  // iOS 2.0
OBJC_EXPORT void objc_msgSendSuper_stret(void);  // iOS 2.0
OBJC_EXPORT void objc_msgSend_fpret(void);  // iOS 2.0
OBJC_EXPORT void method_invoke_stret(void);  // iOS 2.0
#endif
#endif

#endif
