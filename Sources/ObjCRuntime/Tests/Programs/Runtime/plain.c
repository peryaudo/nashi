// SPDX-License-Identifier: Apache-2.0
// The headers of the runtime included from C, where there is no Objective-C: the types are
// structure pointers and the functions are called as C functions.

#include "Helpers.h"
#include <string.h>

#if !defined(OBJC_BOOL_DEFINED) || !defined(OBJC_SUPER)
#error the two macros that say BOOL and objc_super are declared
#endif

// YES and NO are of the type BOOL, not int, and the dispatch functions take no parameters.
_Static_assert(__builtin_types_compatible_p(__typeof__(YES), BOOL) && __builtin_types_compatible_p(__typeof__(NO), BOOL), "YES and NO are BOOL");
_Static_assert(__builtin_types_compatible_p(__typeof__(&objc_msgSend), void (*)(void)) && __builtin_types_compatible_p(IMP, void (*)(void)), "cast before a call");
_Static_assert(__builtin_types_compatible_p(__typeof__(&objc_msgSendSuper), void (*)(void)) && __builtin_types_compatible_p(__typeof__(&method_invoke), void (*)(void)), "cast before a call");

// What OBJC_ENUM and OBJC_OPTIONS name is, in C, the integer type given, and the constants are
// of that type; objc_AssociationPolicy is an enumeration of uintptr_t in every language.
_Static_assert(__builtin_types_compatible_p(RTShade, long) && __builtin_types_compatible_p(RTSides, unsigned long), "the name is the integer type");
_Static_assert(__builtin_types_compatible_p(__typeof__(RTShadeDark), long) && __builtin_types_compatible_p(__typeof__(RTSidesLeft), unsigned long), "and so are the constants");
_Static_assert(__builtin_types_compatible_p(objc_AssociationPolicy, enum objc_AssociationPolicy) && (objc_AssociationPolicy)-1 > 0, "enum objc_AssociationPolicy : uintptr_t");

const long RTPlainValue = 7;

RTSides RTPlainSides(RTShade shade) {
    return shade == RTShadeDark ? RTSidesLeft : RTSidesLeft | RTSidesRight;
}

const char *RTPlainRootClassName(void) {
    return class_getName(objc_lookUpClass("NSObject"));
}

long RTPlainChecks(void) {
    Class root = objc_lookUpClass("NSObject");
    SEL selector = sel_registerName("init");
    CHECK(root != Nil && class_getSuperclass(root) == Nil, "C: the root class is found and has no superclass");
    CHECK(strcmp(sel_getName(selector), "init") == 0 && sel_isEqual(selector, sel_getUid("init")), "C: a selector is registered once");
    CHECK(class_respondsToSelector(root, selector) == YES, "C: BOOL, YES and class_respondsToSelector");
    CHECK(class_getInstanceSize(root) == sizeof(void *), "C: an instance of the root class is one pointer");
    id made = class_createInstance(root, 0);
    CHECK(made != nil && object_getClass(made) == root && object_isClass((id)root) && !object_isClass(made), "C: an instance made by the runtime");
    CHECK(((id (*)(id, SEL))objc_msgSend)(made, sel_registerName("self")) == made, "C: objc_msgSend cast to the method's type");
    struct objc_super up = { .receiver = made, .super_class = root };
    CHECK(((id (*)(struct objc_super *, SEL))objc_msgSendSuper)(&up, sel_registerName("self")) == made, "C: objc_msgSendSuper with the fields of objc_super");
    Method method = class_getInstanceMethod(root, sel_registerName("self"));
    CHECK(((id (*)(id, Method))method_invoke)(made, method) == made && ((id (*)(id, SEL))method_getImplementation(method))(made, sel_registerName("self")) == made,
          "C: method_invoke and an IMP cast to the method's type");
    ((void (*)(id, SEL))objc_msgSend)(made, sel_registerName("release"));
    CHECK(OBJC_OLD_DISPATCH_PROTOTYPES == 0, "C: the dispatch functions are cast unless the client says otherwise");
    BOOL yes = YES, no = NO;
    id nothing = nil;
    Class none = Nil;
    CHECK(YES == 1 && NO == 0 && yes && !no && sizeof(YES) == sizeof(BOOL) && nothing == 0 && none == 0 && !nil && !Nil, "C: YES is 1, NO is 0, nil and Nil are null");
    CHECK(OBJC_SYNC_SUCCESS == 0 && OBJC_SYNC_NOT_OWNING_THREAD_ERROR == -1 && sizeof(objc_AssociationPolicy) == sizeof(uintptr_t), "C: the constants");
    CHECK(OBJC_ASSOCIATION_ASSIGN == 0 && OBJC_ASSOCIATION_RETAIN_NONATOMIC == 1 && OBJC_ASSOCIATION_COPY_NONATOMIC == 3 && OBJC_ASSOCIATION_RETAIN == 01401
          && OBJC_ASSOCIATION_COPY == 01403, "C: the association policies");
    RTSides both = RTSidesLeft | RTSidesRight;
    RTShade shade = RTShadeLight;
    CHECK(RTPlainSides(shade) == both && both == 3 && RTPlainSides(RTShadeDark) == RTSidesLeft && RTShadeDark == -1 && RTPlainValue == 7,
          "C: an enumeration, options, a variable and a function declared with the macros");
    CHECK(sizeof(NSInteger) == sizeof(long) && sizeof(NSUInteger) == sizeof(long) && NSIntegerMax == LONG_MAX, "C: the integer types");
    return 0;
}
