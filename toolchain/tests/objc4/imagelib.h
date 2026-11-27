// SPDX-License-Identifier: Apache-2.0
// The shared library of the image tests (images.m). The program is compiled against this header
// without LIB_GROWN; the library is built without it and, for the test of ivars that move, with
// it, which makes LibBase larger than the program was compiled to expect.

#include <objc/NSObject.h>
#include <objc/runtime.h>

@protocol LibProtocol
- (int)libProtocolMethod;
@end

// Declared here, so each image that names it holds a description of its own.
@protocol Shared
- (int)sharedSelector:(int)value;
@end

@interface LibBase : NSObject <LibProtocol> {
    int a;
#ifdef LIB_GROWN
    long grown[6];
#endif
}
- (int)a;
- (void)setA:(int)value;
- (void)fill;     // writes every ivar of LibBase
- (int)filled;    // 1 if they still hold what -fill wrote
- (int)describe;
@end

@interface NSObject (LibAdditions)
- (int)libAnswer;
@end

// What +load methods of all images recorded, in order, space-separated.
const char *image_events(void);
void image_event(const char *name);

Protocol *lib_protocol(void);          // @protocol(LibProtocol), as the library sees it
Protocol *lib_shared_protocol(void);   // @protocol(Shared), as the library sees it
SEL lib_selector(void);                // @selector(sharedSelector:), as the library sees it
