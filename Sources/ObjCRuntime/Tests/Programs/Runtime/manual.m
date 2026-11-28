// SPDX-License-Identifier: Apache-2.0
// The root class under manual reference counting: retain, release, autorelease and
// retainCount on the runtime, and what the runtime does only where the compiler does not
// count references (object_dispose, objc_msgSendSuper by hand).

#import "Helpers.h"

static long live;
static long initialized;
static long loaded;

@implementation RTTracked
+ (void)load { loaded += 1; }
+ (void)initialize { if (self == [RTTracked class]) initialized += 1; }
+ (long)live { return live; }
- (instancetype)init {
    self = [super init];
    if (self) live += 1;
    return self;
}
- (void)dealloc {
    live -= 1;
    [super dealloc];
}
- (long)greetingLength { return 5; }
@end

@interface RTSubTracked : RTTracked
@end

@implementation RTSubTracked
- (long)greetingLength {
    struct objc_super up = { self, [RTTracked class] };
    return 10 + ((long (*)(struct objc_super *, SEL))objc_msgSendSuper)(&up, _cmd);
}
@end

id RTMakeAutoreleased(void) {
    return [[[RTTracked alloc] init] autorelease];
}

void RTAutoreleaseTracked(void) {
    [[[RTTracked alloc] init] autorelease];
}

long RTManualInitialized(void) {
    return initialized;
}

void RTManualChecks(void) {
    CHECK(loaded == 1, "+load ran once, before main");
    long before = live;
    RTTracked *object = [[RTTracked alloc] init];
    CHECK(initialized == 1, "+initialize ran once, at the first message to the class");
    CHECK(live == before + 1 && [object retainCount] == 1, "alloc and init give one reference");
    CHECK([object retain] == object && [object retainCount] == 2, "retain answers the receiver and adds a reference");
    [object release];
    CHECK([object retainCount] == 1 && live == before + 1, "release takes one away");

    @autoreleasepool {
        CHECK([[object retain] autorelease] == object && [object retainCount] == 2, "autorelease answers the receiver and keeps the reference");
        [[object retain] autorelease];
        CHECK([object retainCount] == 3, "an object may be in a pool twice");
    }
    CHECK([object retainCount] == 1, "the pool releases once for every autorelease");

    @autoreleasepool {
        id inPool = RTMakeAutoreleased();
        CHECK(live == before + 2 && [inPool retainCount] == 1, "an autoreleased object lives while its pool does");
        @autoreleasepool {
            RTMakeAutoreleased();
            CHECK(live == before + 3, "an inner pool");
        }
        CHECK(live == before + 2, "the inner pool is drained alone");
    }
    CHECK(live == before + 1, "the pool deallocates what only it holds");

    CHECK([object class] == [RTTracked class] && [object superclass] == [NSObject class] && [RTTracked superclass] == [NSObject class], "class and superclass");
    CHECK([NSObject superclass] == Nil && [NSObject class] == objc_getClass("NSObject"), "the root class has no superclass");
    CHECK([object self] == object && ![object isProxy] && [object zone] == [object zone], "self, isProxy, zone");
    CHECK([object isEqual:object] && ![object isEqual:[NSObject class]] && ![object isEqual:nil] && [object hash] == (NSUInteger)object, "isEqual: and hash of the root class are identity");
    CHECK([object isKindOfClass:[NSObject class]] && [object isMemberOfClass:[RTTracked class]] && ![object isMemberOfClass:[NSObject class]], "isKindOfClass: and isMemberOfClass:");
    CHECK([object respondsToSelector:@selector(greetingLength)] && ![object respondsToSelector:@selector(count:)], "respondsToSelector:");
    CHECK([object conformsToProtocol:@protocol(RTGreeting)] && [RTTracked conformsToProtocol:@protocol(RTGreeting)] && ![NSObject conformsToProtocol:@protocol(RTGreeting)], "conformsToProtocol:");
    CHECK([RTTracked instancesRespondToSelector:@selector(count)] && [RTTracked isSubclassOfClass:[NSObject class]] && ![NSObject isSubclassOfClass:[RTTracked class]], "instancesRespondToSelector: and isSubclassOfClass:");
    CHECK([object performSelector:@selector(self)] == object, "performSelector:");
    CHECK([NSObject hash] == (NSUInteger)[NSObject class] && [NSObject copyWithZone:NULL] == [NSObject class] && [NSObject mutableCopyWithZone:NULL] == [NSObject class], "a class is its own copy");

    IMP implementation = [object methodForSelector:@selector(greetingLength)];
    CHECK(((long (*)(id, SEL))implementation)(object, @selector(greetingLength)) == 5, "methodForSelector:");
    CHECK([RTTracked instanceMethodForSelector:@selector(greetingLength)] == implementation, "instanceMethodForSelector:");
    Method method = class_getInstanceMethod([RTTracked class], @selector(greetingLength));
    CHECK(((long (*)(id, Method))method_invoke)(object, method) == 5, "method_invoke");

    RTSubTracked *sub = [RTSubTracked new];
    CHECK([sub greetingLength] == 15 && live == before + 2, "new, and objc_msgSendSuper with objc_super");
    [sub release];
    CHECK(live == before + 1, "the last release deallocates");

    RTTracked *copied = object_copy(object, 0);
    CHECK(copied != object && object_getClass(copied) == [RTTracked class] && [copied retainCount] == 1, "object_copy");
    CHECK(object_dispose(copied) == nil, "object_dispose frees without dealloc");
    id raw = class_createInstance([RTTracked class], 16);
    CHECK(object_getIndexedIvars(raw) != NULL && [raw retainCount] == 1 && live == before + 1, "class_createInstance runs no initializer");
    object_dispose(raw);

    @try {
        @throw object;
    } @catch (RTTracked *caught) {
        CHECK(caught == object, "an object is thrown and caught by its class");
    }
    @synchronized (object) {
        CHECK(objc_sync_enter(object) == OBJC_SYNC_SUCCESS && objc_sync_exit(object) == OBJC_SYNC_SUCCESS, "@synchronized, and the lock taken again by its owner");
    }
    CHECK(objc_sync_exit(object) == OBJC_SYNC_NOT_OWNING_THREAD_ERROR, "objc_sync_exit by a thread that does not hold the lock");

    id location = nil;
    @autoreleasepool {
        CHECK(objc_storeWeak(&location, object) == object && objc_loadWeak(&location) == object, "objc_storeWeak and objc_loadWeak");
    }
    CHECK([object retainCount] == 1, "a weak reference holds no reference");
    [object release];
    CHECK(live == before && objc_loadWeak(&location) == nil, "everything is deallocated, and the weak reference is nil");
}
