// SPDX-License-Identifier: Apache-2.0
// Asks the runtime for what the compilers emitted for classes.m (clang) and Classes.swift
// (swiftc): the class lists at start, selectors in both directions, categories in both
// directions, protocols declared on either side, class references in both directions, and the
// property and the instance variable of a Swift class with an Objective-C subclass behind it.
// Run by toolchain/tests/test_objc_metadata.py, in one image with the classes and with the
// classes in a shared library.

#import "SwiftClasses.h"
#import <objc/runtime.h>
#import <objc/message.h>
#import "check.h"

#define MANGLED "_TtC9NMClasses9NMMangled"

static const char *const names[] = {"NMRoot", "NMPlain", "NMNamed", MANGLED, "NMClasses.NMMangled", "NMSub", "NMCounter"};
enum { name_count = sizeof names / sizeof names[0] };
static Class at_start[name_count];
static Class absent_at_start = (Class)names;

// Before main: the image of the classes has registered itself by then, this image too.
__attribute__((constructor))
static void look_at_start(void)
{
    for (int i = 0; i < name_count; i++) at_start[i] = objc_getClass(names[i]);
    absent_at_start = objc_getClass("NMNoSuchClass");
}

static int send_int(id object, const char *selector)
{
    return ((int (*)(id, SEL))objc_msgSend)(object, sel_registerName(selector));
}

static int compare_names(const void *a, const void *b)
{
    return strcmp(*(const char *const *)a, *(const char *const *)b);
}

static void class_lists(void)
{
    for (int i = 0; i < name_count; i++) {
        CHECK(at_start[i] != Nil);
        CHECK(at_start[i] == objc_getClass(names[i]));
    }
    CHECK(absent_at_start == Nil);
    CHECK(at_start[3] == at_start[4]);
    CHECK_STR(class_getName(objc_getClass(MANGLED)), "NMClasses.NMMangled");
    CHECK(class_getSuperclass(objc_getClass("NMNamed")) == objc_getClass("NMRoot"));
    CHECK(class_getSuperclass(objc_getClass(MANGLED)) == [NMRoot class]);
    CHECK(class_getSuperclass([NMSub class]) == objc_getClass("NMNamed"));
    CHECK(class_getSuperclass(object_getClass(objc_getClass("NMNamed"))) == object_getClass([NMRoot class]));

    // The class list of the image that holds the classes, whoever compiled them.
    const char *image = class_getImageName([NMRoot class]);
    CHECK(image != NULL);
    CHECK_STR(class_getImageName(objc_getClass("NMNamed")), image ? image : "");
    CHECK_STR(class_getImageName(objc_getClass(MANGLED)), image ? image : "");
    unsigned count = 0;
    const char **listed = objc_copyClassNamesForImage(image, &count);
    CHECK(count == 6);
    if (listed && count == 6) {
        qsort(listed, count, sizeof *listed, compare_names);
        CHECK_STR(listed[0], "NMClasses.NMMangled");
        CHECK_STR(listed[1], "NMCounter");
        CHECK_STR(listed[2], "NMNamed");
        CHECK_STR(listed[3], "NMPlain");
        CHECK_STR(listed[4], "NMRoot");
        CHECK_STR(listed[5], "NMSub");
    }
    free(listed);
}

static void selectors(void)
{
    NMNamed *named = [[NMNamed alloc] init];
    id mangled = [[objc_getClass(MANGLED) alloc] init];
    NMRoot *root = [[NMRoot alloc] init];

    // Objective-C sends what Swift defines.
    CHECK([named respondsToSelector:@selector(superAnswer)]);
    CHECK([named answer] == 7);
    CHECK([named superAnswer] == 42);
    CHECK(send_int(mangled, "twice") == 42);
    CHECK(![root respondsToSelector:sel_registerName("twice")]);
    CHECK(class_getInstanceMethod([NMNamed class], @selector(answer)) != class_getInstanceMethod([NMRoot class], @selector(answer)));
    CHECK(class_getInstanceMethod(objc_getClass(MANGLED), @selector(answer)) == class_getInstanceMethod([NMRoot class], @selector(answer)));
    CHECK_STR(method_getTypeEncoding(class_getInstanceMethod([NMNamed class], @selector(superAnswer))), "i16@0:8");
    CHECK_STR(method_getTypeEncoding(class_getInstanceMethod([NMNamed class], @selector(ask:))), "i24@0:8@16");

    // Swift sends what Objective-C defines, by selectors its own object file refers to: a
    // selector no Objective-C message names, one to a class, and one to a protocol.
    CHECK([named askOnlySwift:root] == 11);
    NMPlain *plain = [[NMPlain alloc] init];
    CHECK([named ask:plain] == 1);
    named.stored = 9;
    CHECK([named greet] == 9);
    CHECK([named ask:named] == 9);

    [plain release];
    [root release];
    [mangled release];
    [named release];
}

static void categories(void)
{
    NMRoot *root = [[NMRoot alloc] init];
    NMNamed *named = [[NMNamed alloc] init];

    // The extension of an Objective-C class in Swift is a category of the class.
    root.stored = 4;
    CHECK([root fromExtension] == 42);
    CHECK([root countUp] == 4);
    CHECK([named fromExtension] == 7);
    CHECK(class_getInstanceMethod([NMRoot class], @selector(fromExtension)) != NULL);
    CHECK(class_conformsToProtocol([NMRoot class], @protocol(NMCounting)));

    // The category of a Swift class in Objective-C.
    named.stored = 2;
    CHECK([named fromCategory] == 7);
    CHECK(class_getInstanceMethod([NMNamed class], @selector(fromCategory)) != NULL);
    CHECK(class_getInstanceMethod([NMRoot class], @selector(fromCategory)) == NULL);

    [named release];
    [root release];
}

static void protocols(void)
{
    Protocol *greeting = objc_getProtocol("NMGreeting");
    Protocol *counting = objc_getProtocol("NMCounting");
    CHECK(greeting != nil);
    CHECK(counting != nil);
    CHECK(objc_getProtocol("NMNoSuchProtocol") == nil);
    CHECK(protocol_isEqual(greeting, @protocol(NMGreeting)));
    CHECK(protocol_isEqual(counting, @protocol(NMCounting)));

    // A protocol of Objective-C that a Swift class adopts, with the copy of it Swift emitted.
    CHECK(class_conformsToProtocol([NMNamed class], greeting));
    CHECK(class_conformsToProtocol([NMPlain class], greeting));
    CHECK(!class_conformsToProtocol(objc_getClass(MANGLED), greeting));
    unsigned count = 0;
    Protocol * __unsafe_unretained *adopted = class_copyProtocolList([NMNamed class], &count);
    CHECK(count == 1);
    CHECK(adopted && count == 1 && protocol_isEqual(adopted[0], greeting));
    free(adopted);
    CHECK(protocol_getMethodDescription(greeting, @selector(greet), YES, YES).name == @selector(greet));
    CHECK(protocol_getMethodDescription(greeting, @selector(wave), NO, YES).name == @selector(wave));
    CHECK(protocol_getMethodDescription(greeting, @selector(wave), YES, YES).name == NULL);

    // A protocol of Swift that an Objective-C class adopts.
    CHECK(class_conformsToProtocol([NMCounter class], counting));
    CHECK(!class_conformsToProtocol([NMPlain class], counting));
    struct objc_method_description described = protocol_getMethodDescription(counting, @selector(countUp), YES, YES);
    CHECK(described.name == @selector(countUp));
    CHECK_STR(described.types, "i16@0:8");
    NMCounter *counter = [[NMCounter alloc] init];
    CHECK([counter conformsToProtocol:counting]);
    CHECK([counter countUp] == 3);
    [counter release];
}

static void class_references(void)
{
    @autoreleasepool {
        NMNamed *named = [[NMNamed alloc] init];

        // Swift names an Objective-C class: for an allocation, and for a message to the class.
        NMRoot *made = [named make];
        CHECK(object_getClass(made) == [NMRoot class]);
        CHECK(made != (NMRoot *)named);
        CHECK([named answer] == [NMRoot classAnswer]);
        // And the importer's clang does, in the inline function of the header.
        CHECK(object_getClass([named makeInline]) == [NMRoot class]);

        // Objective-C names a Swift class.
        CHECK(object_getClass(named) == objc_getClass("NMNamed"));
        CHECK([named isKindOfClass:[NMRoot class]]);
        CHECK([NMNamed classAnswer] == 7);

        [named release];
    }
}

static void properties_and_ivars(void)
{
    Class named_class = [NMNamed class];
    objc_property_t property = class_getProperty(named_class, "other");
    CHECK(property != NULL);
    CHECK_STR(property ? property_getAttributes(property) : NULL, "T@\"NMRoot\",N,&,Vother");
    Ivar ivar = class_getInstanceVariable(named_class, "other");
    CHECK(ivar != NULL);
    CHECK(ivar && ivar_getOffset(ivar) >= (ptrdiff_t)class_getInstanceSize([NMRoot class]));
    CHECK(class_getInstanceSize(named_class) >= class_getInstanceSize([NMRoot class]) + sizeof(id));

    // The accessors Swift emits and the instance variable the runtime knows are one storage.
    NMNamed *named = [[NMNamed alloc] init];
    NMRoot *root = [[NMRoot alloc] init];
    CHECK(named.other == nil);
    named.other = root;
    CHECK(named.other == root);
    CHECK(ivar && object_getIvar(named, ivar) == root);
    named.stored = 6;
    CHECK(named.stored == 6);

    // An Objective-C subclass compiled without knowing the Swift class's instance variable:
    // the runtime moves its own behind it.
    Ivar extra = class_getInstanceVariable([NMSub class], "extra");
    CHECK(extra != NULL);
    CHECK(extra && ivar && ivar_getOffset(extra) >= ivar_getOffset(ivar) + (ptrdiff_t)sizeof(id));
    CHECK(class_getInstanceSize([NMSub class]) >= class_getInstanceSize(named_class) + sizeof(long));
    NMSub *sub = [[NMSub alloc] init];
    sub.other = root;
    sub->extra = 0x1122334455667788;
    CHECK(sub.other == root);
    CHECK(sub->extra == 0x1122334455667788);
    // Messages to super from Objective-C into the Swift class, and from there on.
    CHECK([sub answer] == 107);
    CHECK([sub superAnswer] == 242);
    CHECK([sub fromExtension] == 107);

    [sub release];
    [named release];
    [root release];
}

int main(void)
{
    class_lists();
    selectors();
    categories();
    protocols();
    class_references();
    properties_and_ivars();
    return done("metadata");
}
