// SPDX-License-Identifier: Apache-2.0
// Class registration: classes compiled into the image are known to the runtime by name with
// their superclass, metaclass, ivars, properties and methods; +load runs before main, a
// superclass before its subclass and a class before its categories; +initialize runs once,
// before the first message; classes made at run time behave like compiled ones.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include "check.h"

static char events[256];
static void event(const char *name) { strcat(events, name); strcat(events, " "); }
static int main_started;
static int loads_before_main;

@interface Animal : NSObject {
    int legs;
    double weight;
@public
    id friend_;
}
@property (nonatomic, assign) int age;
@property (atomic, copy, readonly) id name;
- (int)legs;
+ (int)kingdom;
@end

@interface Dog : Animal {
    char tag;
}
- (int)legs;
- (int)bark:(int)times;
@end

// Defined before its superclass on purpose: +load order follows the hierarchy.
@implementation Dog
+ (void)load { event("load:Dog"); loads_before_main += !main_started; }
+ (void)initialize { if (self == [Dog class]) event("init:Dog"); }
- (int)legs { return [super legs] + 100; }
- (int)bark:(int)times { return times * 2; }
@end

@implementation Animal
+ (void)load { event("load:Animal"); loads_before_main += !main_started; }
+ (void)initialize { if (self == [Animal class]) event("init:Animal"); }
- (instancetype)init { self = [super init]; legs = 4; weight = 2.5; return self; }
- (int)legs { return legs; }
+ (int)kingdom { return 7; }
- (id)name { return nil; }
@end

@interface Animal (Loaded)
@end
@implementation Animal (Loaded)
+ (void)load { event("load:Animal(Loaded)"); loads_before_main += !main_started; }
@end

static int dynamic_value(id self, SEL _cmd) {
    Ivar ivar = class_getInstanceVariable(object_getClass(self), "counter");
    return *(int *)((char *)self + ivar_getOffset(ivar)) + 1000;
}

static int contains_class(Class *list, unsigned count, Class cls) {
    for (unsigned i = 0; i < count; i++) if (list[i] == cls) return 1;
    return 0;
}

static int contains_name(const char **list, unsigned count, const char *name) {
    for (unsigned i = 0; i < count; i++) if (strcmp(list[i], name) == 0) return 1;
    return 0;
}

int main(void)
{
    main_started = 1;

    // +load ran before main, in hierarchy order, classes before categories; no +initialize yet.
    CHECK(loads_before_main == 3);
    CHECK_STR(events, "load:Animal load:Dog load:Animal(Loaded) ");
    events[0] = 0;

    // Lookup by name does not initialize.
    Class animal = objc_getClass("Animal");
    Class dog = objc_lookUpClass("Dog");
    CHECK(animal != Nil && dog != Nil);
    CHECK(objc_lookUpClass("NoSuchClass") == Nil);
    CHECK(objc_getClass("NoSuchClass") == Nil);
    CHECK_STR(events, "");
    CHECK_STR(class_getName(dog), "Dog");
    CHECK(class_getSuperclass(dog) == animal);
    CHECK(class_getSuperclass(animal) == objc_getClass("NSObject"));
    CHECK(class_getSuperclass(objc_getClass("NSObject")) == Nil);
    CHECK(!class_isMetaClass(dog));
    CHECK(class_isMetaClass(object_getClass(dog)));
    CHECK(objc_getMetaClass("Dog") == object_getClass(dog));
    CHECK(class_getSuperclass(object_getClass(dog)) == object_getClass(animal));
    // The metaclass of the root's metaclass is itself; its superclass is the root class.
    Class rootMeta = object_getClass(objc_getClass("NSObject"));
    CHECK(object_getClass(rootMeta) == rootMeta);
    CHECK(class_getSuperclass(rootMeta) == objc_getClass("NSObject"));
    CHECK_STR(events, "");

    // The first message initializes, superclass first, once.
    CHECK([Dog kingdom] == 7);
    CHECK_STR(events, "init:Animal init:Dog ");
    CHECK([Dog class] == dog && [Animal class] == animal);
    Dog *rex = [[Dog alloc] init];
    CHECK([rex legs] == 104);
    CHECK([rex bark:21] == 42);
    CHECK_STR(events, "init:Animal init:Dog ");
    CHECK(object_getClass(rex) == dog);
    CHECK([rex isKindOfClass:animal] && [rex isMemberOfClass:dog] && ![rex isMemberOfClass:animal]);
    CHECK([Dog isSubclassOfClass:animal] && ![Animal isSubclassOfClass:dog]);
    CHECK([rex respondsToSelector:@selector(bark:)] && ![rex respondsToSelector:@selector(meow)]);
    CHECK([Dog instancesRespondToSelector:@selector(legs)]);
    CHECK(class_respondsToSelector(animal, @selector(legs)) && !class_respondsToSelector(animal, @selector(bark:)));

    // Ivars: layout after the superclass, readable through the runtime.
    Ivar legs = class_getInstanceVariable(animal, "legs");
    Ivar weight = class_getInstanceVariable(dog, "weight");
    Ivar tag = class_getInstanceVariable(dog, "tag");
    CHECK(legs && weight && tag);
    CHECK(class_getInstanceVariable(animal, "tag") == NULL);
    CHECK_STR(ivar_getName(weight), "weight");
    CHECK_STR(ivar_getTypeEncoding(weight), "d");
    CHECK(ivar_getOffset(legs) >= (ptrdiff_t)sizeof(Class));
    CHECK(ivar_getOffset(weight) > ivar_getOffset(legs));
    CHECK(ivar_getOffset(tag) >= (ptrdiff_t)class_getInstanceSize(animal) - 8);
    CHECK(class_getInstanceSize(dog) >= class_getInstanceSize(animal));
    CHECK(class_getInstanceSize(animal) >= sizeof(Class) + sizeof(int) + sizeof(double) + sizeof(id) + sizeof(int));
    CHECK(*(int *)((char *)rex + ivar_getOffset(legs)) == 4);
    CHECK(*(double *)((char *)rex + ivar_getOffset(weight)) == 2.5);
    Animal *other = [[Animal alloc] init];
    object_setIvar(rex, class_getInstanceVariable(dog, "friend_"), other);
    CHECK(rex->friend_ == other);
    CHECK(object_getIvar(rex, class_getInstanceVariable(dog, "friend_")) == other);
    unsigned count = 0;
    Ivar *ivars = class_copyIvarList(animal, &count);
    CHECK(count == 4);  // legs, weight, friend_, _age
    free(ivars);
    ivars = class_copyIvarList(dog, &count);
    CHECK(count == 1 && ivars && ivars[0] == tag);
    free(ivars);

    // Properties.
    objc_property_t age = class_getProperty(animal, "age");
    objc_property_t name = class_getProperty(dog, "name");
    CHECK(age && name);
    CHECK_STR(property_getName(age), "age");
    CHECK_STR(property_getAttributes(age), "Ti,N,V_age");
    CHECK_STR(property_getAttributes(name), "T@,R,C");
    rex.age = 9;
    CHECK(rex.age == 9 && [rex age] == 9);
    objc_property_t *properties = class_copyPropertyList(animal, &count);
    CHECK(count == 2);
    free(properties);

    // Methods.
    Method legsMethod = class_getInstanceMethod(dog, @selector(legs));
    CHECK(legsMethod && legsMethod != class_getInstanceMethod(animal, @selector(legs)));
    CHECK(method_getName(legsMethod) == @selector(legs));
    CHECK_STR(method_getTypeEncoding(class_getInstanceMethod(dog, @selector(bark:))), "i20@0:8i16");
    CHECK(class_getClassMethod(dog, @selector(kingdom)) == class_getClassMethod(animal, @selector(kingdom)));
    CHECK(class_getInstanceMethod(dog, @selector(meow)) == NULL);
    Method *methods = class_copyMethodList(dog, &count);
    CHECK(count == 2);  // legs, bark:
    free(methods);
    CHECK(sel_registerName("bark:") == @selector(bark:));
    CHECK_STR(sel_getName(@selector(bark:)), "bark:");
    CHECK(sel_isEqual(sel_getUid("legs"), @selector(legs)));

    // The class list and the image of a class.
    int total = objc_getClassList(NULL, 0);
    CHECK(total >= 3);
    Class *all = objc_copyClassList(&count);
    CHECK((int)count == total);
    CHECK(contains_class(all, count, dog) && contains_class(all, count, animal));
    CHECK(contains_class(all, count, objc_getClass("NSObject")));
    free(all);
    const char *image = class_getImageName(dog);
    CHECK(image != NULL);
    const char **names = image ? objc_copyClassNamesForImage(image, &count) : NULL;
    CHECK(names != NULL && count == 2);
    CHECK(names && contains_name(names, count, "Dog") && contains_name(names, count, "Animal"));
    free(names);

    // A class made at run time.
    Class robot = objc_allocateClassPair(animal, "Robot", 0);
    CHECK(robot != Nil);
    CHECK(objc_lookUpClass("Robot") == Nil);  // not registered yet
    CHECK(class_addIvar(robot, "counter", sizeof(int), 2, "i"));
    CHECK(!class_addIvar(robot, "counter", sizeof(int), 2, "i"));
    CHECK(class_addMethod(robot, sel_registerName("value"), (IMP)dynamic_value, "i@:"));
    CHECK(!class_addMethod(robot, sel_registerName("value"), (IMP)dynamic_value, "i@:"));
    objc_registerClassPair(robot);
    CHECK(objc_lookUpClass("Robot") == robot);
    CHECK(objc_allocateClassPair(animal, "Robot", 0) == Nil);  // the name is taken
    CHECK(!class_addIvar(robot, "late", sizeof(int), 2, "i"));  // registered classes take no ivars
    id robby = [[robot alloc] init];
    Ivar counter = class_getInstanceVariable(robot, "counter");
    CHECK(counter && ivar_getOffset(counter) >= (ptrdiff_t)class_getInstanceSize(animal) - 8);
    *(int *)((char *)robby + ivar_getOffset(counter)) = 5;
    CHECK(((int (*)(id, SEL))objc_msgSend)(robby, sel_registerName("value")) == 1005);
    CHECK([robby legs] == 4);  // inherited, with the superclass's init
    CHECK([robby isKindOfClass:animal]);

    // Changing the class of an object.
    CHECK(object_setClass(rex, animal) == dog);
    CHECK([rex legs] == 4);
    CHECK(object_setClass(rex, dog) == animal);
    CHECK([rex legs] == 104);

    // A disposed class is gone.
    [robby release];
    objc_disposeClassPair(robot);
    CHECK(objc_lookUpClass("Robot") == Nil);
    Class again = objc_allocateClassPair(animal, "Robot", 0);
    CHECK(again != Nil);
    objc_registerClassPair(again);
    CHECK(objc_lookUpClass("Robot") == again);

    [rex release];
    [other release];
    return done("classes");
}
