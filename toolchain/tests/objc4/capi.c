// SPDX-License-Identifier: Apache-2.0
// A C program that links the runtime and has no Objective-C of its own and no objcrt.o: the
// runtime's own image is registered when the library is loaded, so its root class is there,
// and classes can be made and sent messages through the C interface alone.

#include <objc/runtime.h>
#include <objc/message.h>
#include "check.h"

static long twice(id self, SEL _cmd, long n) { return 2 * n; }

int main(void)
{
    Class root = objc_getClass("NSObject");
    CHECK(root != Nil);
    CHECK_STR(class_getName(root), "NSObject");
    CHECK(class_getSuperclass(root) == Nil);
    CHECK(objc_getProtocol("NSObject") != NULL);
    CHECK(class_respondsToSelector(root, sel_registerName("retain")));

    Class made = objc_allocateClassPair(root, "MadeInC", 0);
    CHECK(made != Nil);
    CHECK(class_addMethod(made, sel_registerName("twice:"), (IMP)twice, "l@:l"));
    objc_registerClassPair(made);
    id object = ((id (*)(id, SEL))objc_msgSend)((id)made, sel_registerName("new"));
    CHECK(object != NULL);
    CHECK(object_getClass(object) == made);
    CHECK(((long (*)(id, SEL, long))objc_msgSend)(object, sel_registerName("twice:"), 21) == 42);
    CHECK(((Class (*)(id, SEL))objc_msgSend)(object, sel_registerName("class")) == made);
    ((void (*)(id, SEL))objc_msgSend)(object, sel_registerName("release"));

    unsigned count = 0;
    const char **images = objc_copyImageNames(&count);
    CHECK(count == 1);  // the runtime itself
    free(images);
    return done("capi");
}
