// SPDX-License-Identifier: Apache-2.0
// Images: a shared library the program links, the program's own object files, a library
// without Objective-C and an image loaded with dlopen() each register with the runtime. The
// library's classes are there before the program's +load methods run; classes, categories,
// protocols and selectors work across images; a subclass's ivars move when the superclass in
// the library has grown since the program was compiled; an image loaded later adds its classes
// and its categories on classes already in use, and stays usable after dlclose().
//
// Prints its layout line, which differs between the two builds of the library, then `done`.

#include "imagelib.h"
#include <objc/message.h>
#include <objc/objc-internal.h>
#include <dlfcn.h>
#include "check.h"

int plain_value(void);
Protocol *more_shared_protocol(void);

static int lib_ready_at_load;

@interface Derived : LibBase {
    int own;
    long own2;
}
- (void)setOwn;
- (int)ownIntact;
@end
@implementation Derived
+ (void)load {
    image_event("main:Derived");
    // The library was registered first: its class and its category already work.
    lib_ready_at_load = (objc_lookUpClass("LibBase") != Nil) && ([self libAnswer] == 42);
}
- (void)setOwn { own = 0x7777; own2 = 0x3333333333333333L; }
- (int)ownIntact { return own == 0x7777 && own2 == 0x3333333333333333L; }
- (int)describe { return [super describe] + 100; }
@end

@interface Host : NSObject
- (int)hostValue;
- (int)replaceable;
@end
@implementation Host
- (int)hostValue { return 10; }
- (int)replaceable { return 1; }
@end

@interface LibBase (HostCategory)
- (int)hostExtra;
@end
@implementation LibBase (HostCategory)
+ (void)load { image_event("main:LibBase(HostCategory)"); }
- (int)hostExtra { return [self a] * 2; }
@end

@interface MoreClass : NSObject
+ (int)more;
@end
@interface LibBase (MoreCategory)
- (int)moreExtra;
@end

static int ends_with(const char *s, const char *suffix) {
    size_t n = s ? strlen(s) : 0, m = strlen(suffix);
    return n >= m && strcmp(s + n - m, suffix) == 0;
}
static int count_ending(const char **list, unsigned count, const char *suffix) {
    int found = 0;
    for (unsigned i = 0; i < count; i++) found += ends_with(list[i], suffix);
    return found;
}
static int has_name(const char **list, unsigned count, const char *name) {
    for (unsigned i = 0; i < count; i++) if (strcmp(list[i], name) == 0) return 1;
    return 0;
}
static int before(const char *first, const char *second) {
    const char *a = strstr(image_events(), first), *b = strstr(image_events(), second);
    return a && b && a < b;
}

static int images_seen;
static void image_added(const struct mach_header *header) { images_seen++; }

int main(int argc, char **argv)
{
    if (argc != 2) { fprintf(stderr, "usage: images <plugin>\n"); return 2; }

    // +load: the library's before the program's, a class before the categories on it.
    CHECK(lib_ready_at_load == 1);
    CHECK(before("lib:LibBase", "main:Derived"));
    CHECK(before("lib:NSObject(LibAdditions)", "main:Derived"));
    CHECK(before("main:Derived", "main:LibBase(HostCategory)"));
    CHECK(before("main:MoreClass", "main:LibBase(HostCategory)"));
    CHECK(strstr(image_events(), "plugin:") == NULL);

    // A subclass of the library's class, with ivars after however large the superclass is now.
    Class libBase = objc_getClass("LibBase"), derived = objc_getClass("Derived");
    CHECK(class_getSuperclass(derived) == libBase);
    Ivar own = class_getInstanceVariable(derived, "own"), own2 = class_getInstanceVariable(derived, "own2");
    printf("layout: LibBase %zu, own at %td, own2 at %td, Derived %zu\n", class_getInstanceSize(libBase),
           ivar_getOffset(own), ivar_getOffset(own2), class_getInstanceSize(derived));
    CHECK(ivar_getOffset(own) >= (ptrdiff_t)class_getInstanceSize(libBase) - 4);
    CHECK(class_getInstanceSize(derived) >= (size_t)ivar_getOffset(own2) + sizeof(long));
    Derived *d = [[Derived alloc] init];
    [d setOwn];
    [d fill];
    CHECK([d ownIntact]);   // the library's ivars and the program's do not overlap
    [d setOwn];
    CHECK([d filled]);
    [d setA:21];
    CHECK([d a] == 21);
    CHECK(*(int *)((char *)d + ivar_getOffset(own)) == 0x7777);
    CHECK([d describe] == 101);

    // Categories from three places on the library's class, and the library's on the root class.
    CHECK([d hostExtra] == 42 && [d moreExtra] == 28);
    CHECK([d libAnswer] == 42 && [Derived libAnswer] == 42);
    LibBase *base = [[LibBase alloc] init];
    [base setA:5];
    CHECK([base hostExtra] == 10 && [base libProtocolMethod] == 17);
    CHECK([MoreClass more] == 64);

    // One protocol and one selector, whichever image names them.
    CHECK(@protocol(LibProtocol) == lib_protocol());
    CHECK(@protocol(Shared) == lib_shared_protocol());
    CHECK(@protocol(Shared) == more_shared_protocol());
    CHECK(objc_getProtocol("Shared") == @protocol(Shared));
    CHECK(@selector(sharedSelector:) == lib_selector());
    CHECK([Derived conformsToProtocol:lib_protocol()]);

    // Which image a class is in, and which images there are.
    const char *program = class_getImageName(derived);
    const char *library = class_getImageName(libBase);
    CHECK(program != NULL && library != NULL);
    CHECK(ends_with(library, "libimagelib.so"));
    CHECK(program && class_getImageName(objc_getClass("MoreClass")) && strcmp(program, class_getImageName(objc_getClass("MoreClass"))) == 0);
    CHECK(ends_with(class_getImageName(objc_getClass("NSObject")), "libobjc.so.A"));
    unsigned count = 0;
    const char **images = objc_copyImageNames(&count);
    CHECK(count == 3);  // the runtime, the library, the program; not the one without Objective-C
    CHECK(count_ending(images, count, "libimagelib.so") == 1 && count_ending(images, count, "libobjc.so.A") == 1);
    CHECK(count_ending(images, count, "libimageplain.so") == 0);
    CHECK(program && has_name(images, count, program));
    free(images);
    CHECK(plain_value() == 123);
    const char **names = objc_copyClassNamesForImage(library, &count);
    CHECK(count == 1 && names && strcmp(names[0], "LibBase") == 0);
    free(names);
    names = objc_copyClassNamesForImage(program, &count);
    CHECK(count == 3 && names && has_name(names, count, "Derived") && has_name(names, count, "Host") && has_name(names, count, "MoreClass"));
    free(names);
    CHECK(objc_copyClassNamesForImage("/no/such/image", &count) == NULL && count == 0);

    // A function that is told of every image: called for the three so far.
    objc_addLoadImageFunc(image_added);
    CHECK(images_seen == 3);

    // An image loaded while the program runs.
    Host *host = [[Host alloc] init];
    SEL fromPlugin = sel_registerName("fromPlugin");
    CHECK([host hostValue] == 10 && [host replaceable] == 1);  // now cached
    CHECK(![host respondsToSelector:fromPlugin]);
    CHECK(objc_lookUpClass("Plugin") == Nil);
    void *handle = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
    CHECK(handle != NULL);
    if (!handle) { fprintf(stderr, "dlopen: %s\n", dlerror()); return done("images"); }
    CHECK(before("main:Derived", "plugin:Plugin"));
    CHECK(before("plugin:Plugin", "plugin:Host(FromPlugin)"));
    CHECK(images_seen == 4);
    Class plugin = objc_lookUpClass("Plugin");
    CHECK(plugin != Nil && class_getSuperclass(plugin) == libBase);
    CHECK(ends_with(class_getImageName(plugin), "libimageplugin.so"));
    id p = [[plugin alloc] init];
    CHECK(((int (*)(id, SEL))objc_msgSend)(p, sel_registerName("pluginValue")) == 342);
    CHECK([p describe] == 2001 && [p hostExtra] == 0);
    [p fill];
    CHECK([p filled]);
    // Its categories reach the class the program was already using.
    CHECK([host respondsToSelector:fromPlugin]);
    CHECK(((int (*)(id, SEL))objc_msgSend)(host, fromPlugin) == 11);
    CHECK([host replaceable] == 2);
    images = objc_copyImageNames(&count);
    CHECK(count == 4 && count_ending(images, count, "libimageplugin.so") == 1);
    free(images);

    // dlclose() does not take the image away: the runtime keeps using its classes.
    CHECK(dlclose(handle) == 0);
    CHECK(objc_lookUpClass("Plugin") == plugin);
    id q = [[plugin alloc] init];
    CHECK(((int (*)(id, SEL))objc_msgSend)(q, sel_registerName("pluginValue")) == 342);
    CHECK(((int (*)(id, SEL))objc_msgSend)(host, fromPlugin) == 11);
    // Loading it again is the same image, not a second registration.
    size_t events_before = strlen(image_events());
    void *again = dlopen(argv[1], RTLD_NOW | RTLD_LOCAL);
    CHECK(again != NULL);
    CHECK(strlen(image_events()) == events_before);
    CHECK(images_seen == 4);
    CHECK(objc_lookUpClass("Plugin") == plugin);

    [q release]; [p release]; [host release]; [base release]; [d release];
    return done("images");
}
