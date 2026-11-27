// SPDX-License-Identifier: Apache-2.0
// Protocols: compiled protocols are known by name with their methods, properties and inherited
// protocols; conformance is found for a class, its subclasses and through protocol
// inheritance; protocols made at run time behave like compiled ones.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include <objc/Protocol.h>
#include "check.h"

@protocol Named
- (const char *)name;
@property (nonatomic, readonly) int rank;
@optional
- (int)nickname:(int)index;
+ (int)registry;
@end

@protocol Ranked <Named>
- (int)compare:(id)other;
@end

@protocol Unused
- (void)never;
@end

@interface Player : NSObject <Ranked>
@end
@implementation Player
- (const char *)name { return "player"; }
- (int)rank { return 1; }
- (int)compare:(id)other { return 0; }
@end

@interface Captain : Player
@end
@implementation Captain
@end

@interface Bystander : NSObject
@end
@implementation Bystander
@end

static int has_protocol(Protocol * __unsafe_unretained *list, unsigned count, Protocol *p) {
    for (unsigned i = 0; i < count; i++) if (protocol_isEqual(list[i], p)) return 1;
    return 0;
}

int main(void)
{
    Protocol *named = @protocol(Named);
    Protocol *ranked = @protocol(Ranked);
    Protocol *unused = @protocol(Unused);

    // Lookup by name gives the object that @protocol names.
    CHECK(objc_getProtocol("Named") == named);
    CHECK(objc_getProtocol("Ranked") == ranked);
    CHECK(objc_getProtocol("NoSuchProtocol") == nil);
    CHECK_STR(protocol_getName(ranked), "Ranked");
    CHECK(protocol_isEqual(named, objc_getProtocol("Named")) && !protocol_isEqual(named, ranked));
    // A protocol is an object of the runtime's Protocol class.
    CHECK(object_getClass(named) == objc_getClass("Protocol") || class_getSuperclass(object_getClass(named)) != Nil);

    // Conformance: direct, inherited by a subclass, and through an inherited protocol.
    CHECK(class_conformsToProtocol([Player class], ranked));
    CHECK(class_conformsToProtocol([Player class], named));
    CHECK([Player conformsToProtocol:named] && [Captain conformsToProtocol:ranked]);
    Captain *captain = [[Captain alloc] init];
    CHECK([captain conformsToProtocol:named]);
    CHECK(![Player conformsToProtocol:unused]);
    CHECK(![Bystander conformsToProtocol:named]);
    // class_conformsToProtocol does not look at superclasses; +conformsToProtocol: does.
    CHECK(!class_conformsToProtocol([Captain class], ranked));
    CHECK(protocol_conformsToProtocol(ranked, named));
    CHECK(!protocol_conformsToProtocol(named, ranked));
    CHECK(protocol_conformsToProtocol(named, named));

    // Methods of a protocol, by kind.
    struct objc_method_description d;
    d = protocol_getMethodDescription(named, @selector(name), YES, YES);
    CHECK(d.name == @selector(name) && d.types != NULL);
    CHECK_STR(d.types, "r*16@0:8");
    d = protocol_getMethodDescription(named, @selector(nickname:), NO, YES);
    CHECK(d.name == @selector(nickname:));
    d = protocol_getMethodDescription(named, @selector(nickname:), YES, YES);  // it is optional
    CHECK(d.name == NULL && d.types == NULL);
    d = protocol_getMethodDescription(named, @selector(registry), NO, NO);     // a class method
    CHECK(d.name == @selector(registry));
    d = protocol_getMethodDescription(named, @selector(registry), NO, YES);
    CHECK(d.name == NULL);
    // Found through the protocol that inherits it.
    d = protocol_getMethodDescription(ranked, @selector(name), YES, YES);
    CHECK(d.name == @selector(name));
    unsigned count = 0;
    struct objc_method_description *list = protocol_copyMethodDescriptionList(named, YES, YES, &count);
    CHECK(count == 2);  // name, rank
    CHECK(list && (list[0].name == @selector(name) || list[1].name == @selector(name)));
    free(list);
    list = protocol_copyMethodDescriptionList(named, NO, YES, &count);
    CHECK(count == 1 && list && list[0].name == @selector(nickname:));
    free(list);
    list = protocol_copyMethodDescriptionList(named, NO, NO, &count);
    CHECK(count == 1 && list && list[0].name == @selector(registry));
    free(list);
    list = protocol_copyMethodDescriptionList(ranked, YES, YES, &count);
    CHECK(count == 1 && list && list[0].name == @selector(compare:));  // its own only
    free(list);
    objc_property_t rank = protocol_getProperty(named, "rank", YES, YES);
    CHECK(rank != NULL);
    CHECK(rank && strcmp(property_getName(rank), "rank") == 0);
    CHECK(protocol_getProperty(ranked, "rank", YES, YES) == rank);  // through the inherited protocol
    CHECK(protocol_getProperty(named, "rank", YES, NO) == NULL);    // it is no class property
    CHECK(protocol_getProperty(named, "none", YES, YES) == NULL);

    // Lists.
    Protocol * __unsafe_unretained *adopted = protocol_copyProtocolList(ranked, &count);
    CHECK(count == 1 && adopted && protocol_isEqual(adopted[0], named));
    free(adopted);
    adopted = class_copyProtocolList([Player class], &count);
    CHECK(count == 1 && adopted && protocol_isEqual(adopted[0], ranked));
    free(adopted);
    adopted = objc_copyProtocolList(&count);
    CHECK(count >= 3);
    CHECK(has_protocol(adopted, count, named) && has_protocol(adopted, count, ranked) && has_protocol(adopted, count, unused));
    CHECK(has_protocol(adopted, count, objc_getProtocol("NSObject")));  // of the runtime's own image
    free(adopted);

    // A protocol made at run time.
    Protocol *made = objc_allocateProtocol("Made");
    CHECK(made != nil);
    CHECK(objc_getProtocol("Made") == nil);  // not registered yet
    protocol_addMethodDescription(made, sel_registerName("madeMethod"), "v@:", YES, YES);
    protocol_addProtocol(made, named);
    objc_registerProtocol(made);
    CHECK(objc_getProtocol("Made") == made);
    CHECK(objc_allocateProtocol("Made") == nil);  // the name is taken
    CHECK(objc_allocateProtocol("Named") == nil);
    CHECK(protocol_conformsToProtocol(made, named));
    d = protocol_getMethodDescription(made, sel_registerName("madeMethod"), YES, YES);
    CHECK(d.name == sel_registerName("madeMethod"));
    CHECK(!class_conformsToProtocol([Bystander class], made));
    CHECK(class_addProtocol([Bystander class], made));
    CHECK(!class_addProtocol([Bystander class], made));
    CHECK(class_conformsToProtocol([Bystander class], made));
    CHECK([Bystander conformsToProtocol:named]);  // through the protocol that Made inherits

    [captain release];
    return done("protocols");
}
