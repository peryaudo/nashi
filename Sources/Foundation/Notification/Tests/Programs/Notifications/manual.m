// SPDX-License-Identifier: Apache-2.0
// The witness of weak loads (Helpers.h). The runtime asks a class that answers
// retainWeakReference itself whether a weak reference to an instance may be loaded, so the
// method sees every load; the answer is that of the root class.

#import "Helpers.h"
#import <objc/message.h>
#import <objc/runtime.h>

void (*NTWeakLoadHook)(void);

@implementation NTWeakLoadWitness

- (BOOL)retainWeakReference {
    if (NTWeakLoadHook) {
        NTWeakLoadHook();
    }
    struct objc_super root = {self, [NSObject class]};
    return ((BOOL (*)(struct objc_super *, SEL))objc_msgSendSuper)(&root, sel_registerName("retainWeakReference"));
}

@end
