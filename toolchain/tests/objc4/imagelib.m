// SPDX-License-Identifier: Apache-2.0
// See imagelib.h.

#include "imagelib.h"
#include <string.h>

static char events[512];

const char *image_events(void) { return events; }
void image_event(const char *name) { strcat(events, name); strcat(events, " "); }

@implementation LibBase
+ (void)load { image_event("lib:LibBase"); }
- (int)a { return a; }
- (void)setA:(int)value { a = value; }
- (void)fill {
    a = 0x5a5a;
#ifdef LIB_GROWN
    for (int i = 0; i < 6; i++) grown[i] = 0x1111111111111111L * (i + 1);
#endif
}
- (int)filled {
    if (a != 0x5a5a) return 0;
#ifdef LIB_GROWN
    for (int i = 0; i < 6; i++) if (grown[i] != 0x1111111111111111L * (i + 1)) return 0;
#endif
    return 1;
}
- (int)describe { return 1; }
- (int)libProtocolMethod { return 17; }
@end

@implementation NSObject (LibAdditions)
+ (void)load { image_event("lib:NSObject(LibAdditions)"); }
- (int)libAnswer { return 42; }
@end

Protocol *lib_protocol(void) { return @protocol(LibProtocol); }
Protocol *lib_shared_protocol(void) { return @protocol(Shared); }
SEL lib_selector(void) { return @selector(sharedSelector:); }
