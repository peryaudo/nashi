// SPDX-License-Identifier: Apache-2.0
// What becomes of a message its receiver has no method for
// (https://developer.apple.com/documentation/objectivec/nsobject-swift.class/forwardingtarget(for:),
// https://developer.apple.com/documentation/objectivec/nsobject-swift.class/doesnotrecognizeselector(_:)).
// The runtime library hands such a message to the handler set with objc_setForwardHandler,
// with the registers still holding the message's arguments; the module's library sets the
// handler when it is loaded, so that forwarding does not depend on Foundation.
//
// - The receiver is asked for forwardingTargetForSelector:. An object other than nil and the
//   receiver gets the message in the receiver's place, with the same arguments.
// - Otherwise the message would be made an NSInvocation from the receiver's
//   methodSignatureForSelector: and given to forwardInvocation:. A receiver that keeps the
//   root class's methodSignatureForSelector: has no signature for a selector it does not
//   respond to, and is sent doesNotRecognizeSelector:. A receiver with a
//   methodSignatureForSelector: of its own needs NSInvocation, which is not implemented.
// - A receiver whose root class is not NSObject may have none of these methods. Each is sent
//   only to a receiver that responds to it; one that has no doesNotRecognizeSelector: ends
//   the process here, with the line the runtime library writes for an unrecognized selector.

#import <objc/NSObject.h>
#import <objc/runtime.h>
#include <stdio.h>
#include <stdlib.h>
#import "NashiUnimplemented.h"

// ForwardingTrampoline-<architecture>.S: the handler of a message, and on x86_64 the handler of
// a message whose result is returned in memory, which comes with the result's address first
// (https://developer.apple.com/documentation/objectivec/objc_msgsend_stret). aarch64 has no
// such convention: one handler takes both.
extern void _NashiForwardMessage(void);
#if defined(__x86_64__)
extern void _NashiForwardMessageStret(void);
#define NASHI_FORWARD_STRET _NashiForwardMessageStret
#else
#define NASHI_FORWARD_STRET _NashiForwardMessage
#endif

__attribute__((visibility("hidden")))
id _NashiForwardingTarget(id receiver, SEL selector) {
    Class receiverClass = object_getClass(receiver);
    BOOL isClass = class_isMetaClass(receiverClass);
    if (class_respondsToSelector(receiverClass, @selector(forwardingTargetForSelector:))) {
        id target = [receiver forwardingTargetForSelector:selector];
        if (target != nil && target != receiver) {
            return target;
        }
    }
    SEL signature = @selector(methodSignatureForSelector:);
    Class root = isClass ? object_getClass([NSObject class]) : [NSObject class];
    if (class_respondsToSelector(receiverClass, signature)
        && class_getMethodImplementation(receiverClass, signature) != class_getMethodImplementation(root, signature)) {
        NASHI_UNIMPLEMENTED("NSObject.forwardInvocation:");
    }
    if (class_respondsToSelector(receiverClass, @selector(doesNotRecognizeSelector:))) {
        [receiver doesNotRecognizeSelector:selector];
    }
    fprintf(stderr, "%c[%s %s]: unrecognized selector sent to instance %p\n", isClass ? '+' : '-', object_getClassName(receiver), sel_getName(selector), receiver);
    abort();
}

__attribute__((constructor))
static void installForwardHandler(void) {
    objc_setForwardHandler((void *)_NashiForwardMessage, (void *)NASHI_FORWARD_STRET);
}
