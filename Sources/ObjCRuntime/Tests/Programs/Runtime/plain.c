// SPDX-License-Identifier: Apache-2.0
// The headers of the runtime included from C, where there is no Objective-C: the types are
// structure pointers and the functions are called as C functions.

#include "Helpers.h"
#include <string.h>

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
    ((void (*)(id, SEL))objc_msgSend)(made, sel_registerName("release"));
    CHECK(OBJC_SYNC_SUCCESS == 0 && OBJC_ASSOCIATION_RETAIN == 01401 && sizeof(objc_AssociationPolicy) == sizeof(uintptr_t), "C: the constants");
    CHECK(sizeof(NSInteger) == sizeof(long) && sizeof(NSUInteger) == sizeof(long) && NSIntegerMax == LONG_MAX, "C: the integer types");
    return 0;
}
