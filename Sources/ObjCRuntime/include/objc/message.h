// SPDX-License-Identifier: Apache-2.0
// The functions that send a message, declared from
// https://developer.apple.com/documentation/objectivec/objc_msgsend,
// https://developer.apple.com/documentation/objectivec/objc_msgsendsuper,
// https://developer.apple.com/documentation/objectivec/method_invoke and
// https://developer.apple.com/documentation/objectivec/objc_super-swift.struct.
// In Objective-C each is declared without parameters, as the documentation declares it: a
// caller casts the function to the type of the method it calls. In Swift they are variadic
// (OBJC_OLD_DISPATCH_PROTOTYPES, <objc/objc-api.h>), which Swift cannot call: the
// documentation states no Swift declaration for them. The variants for structure and
// floating-point results are not on iOS for arm64 and are not declared.

#ifndef _OBJC_MESSAGE_H_
#define _OBJC_MESSAGE_H_

#include <objc/objc.h>
#include <objc/runtime.h>

struct objc_super {
    __unsafe_unretained _Nonnull id receiver;
    __unsafe_unretained _Nonnull Class super_class;
};
#define OBJC_SUPER

#if !OBJC_OLD_DISPATCH_PROTOTYPES
OBJC_EXPORT void objc_msgSend(void /* id self, SEL op, ... */);  // iOS 2.0
OBJC_EXPORT void objc_msgSendSuper(void /* struct objc_super *super, SEL op, ... */);  // iOS 2.0
OBJC_EXPORT void method_invoke(void /* id receiver, Method m, ... */);  // iOS 2.0
#else
OBJC_EXPORT id _Nullable objc_msgSend(id _Nullable self, SEL _Nonnull op, ...);  // iOS 2.0
OBJC_EXPORT id _Nullable objc_msgSendSuper(struct objc_super * _Nonnull super, SEL _Nonnull op, ...);  // iOS 2.0
OBJC_EXPORT id _Nullable method_invoke(id _Nullable receiver, Method _Nonnull m, ...);  // iOS 2.0
#endif

#endif
