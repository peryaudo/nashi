// SPDX-License-Identifier: Apache-2.0
// Categories: their instance and class methods join the class, a category's method replaces
// the class's own of the same name, properties and protocols of a category are found through
// the class, a category on the root class of the runtime's own image reaches every object, and
// a category on a class that is already in use (methods cached) still takes effect.

#include <objc/NSObject.h>
#include <objc/runtime.h>
#include <objc/message.h>
#include "check.h"

@protocol Describable
- (int)describe;
@end

@interface Shape : NSObject
- (int)sides;
- (int)area;
+ (int)dimensions;
@end
@implementation Shape
- (int)sides { return 0; }
- (int)area { return 1; }
+ (int)dimensions { return 2; }
@end

@interface Square : Shape
@end
@implementation Square
- (int)sides { return 4; }
@end

@interface Shape (Geometry) <Describable>
@property (nonatomic, readonly) int perimeter;
@property (class, nonatomic, readonly) int count;
- (int)corners;
+ (int)limit;
@end
@implementation Shape (Geometry)
- (int)perimeter { return 40; }
+ (int)count { return 3; }
- (int)corners { return [self sides]; }
+ (int)limit { return 99; }
- (int)describe { return 1000 + [self sides]; }
// Replaces the method of the class itself.
- (int)area { return 2; }
+ (int)dimensions { return 3; }
@end

@interface Square (Corners)
@end
@implementation Square (Corners)
- (int)corners { return 400; }
@end

// A category on the runtime's own root class.
@interface NSObject (Universal)
- (int)universal;
+ (int)universalClass;
@end
@implementation NSObject (Universal)
- (int)universal { return 5; }
+ (int)universalClass { return 6; }
@end

static int late_sides(id self, SEL _cmd) { return 12; }

int main(void)
{
    Shape *shape = [[Shape alloc] init];
    Square *square = [[Square alloc] init];

    for (int pass = 0; pass < 2; pass++) {
        // Methods a category adds.
        CHECK([shape corners] == 0);
        CHECK([Shape limit] == 99 && [Square limit] == 99);
        CHECK([shape perimeter] == 40 && shape.perimeter == 40);
        CHECK(Shape.count == 3);
        // A category method replaces the class's own; a subclass's own still overrides it.
        CHECK([shape area] == 2 && [square area] == 2);
        CHECK([Shape dimensions] == 3);
        CHECK([square sides] == 4);
        // A category on the subclass overrides the category on the superclass.
        CHECK([square corners] == 400);
        CHECK([square describe] == 1004 && [shape describe] == 1000);
        // The category on the root class.
        CHECK([shape universal] == 5 && [square universal] == 5);
        CHECK([Shape universalClass] == 6 && [NSObject universalClass] == 6);
        // A class is an instance of the root class as well.
        CHECK(((int (*)(id, SEL))objc_msgSend)([Square class], @selector(universal)) == 5);
    }
    NSObject *plain = [[NSObject alloc] init];
    CHECK([plain universal] == 5);
    CHECK([plain respondsToSelector:@selector(universal)]);

    // What the runtime reports about the class includes the categories.
    CHECK([shape respondsToSelector:@selector(corners)]);
    CHECK(class_getInstanceMethod([Shape class], @selector(corners)) != NULL);
    CHECK(class_getClassMethod([Shape class], @selector(limit)) != NULL);
    CHECK(class_conformsToProtocol([Shape class], @protocol(Describable)));
    CHECK([Square conformsToProtocol:@protocol(Describable)]);
    CHECK(class_getProperty([Shape class], "perimeter") != NULL);
    CHECK(class_getProperty(object_getClass([Shape class]), "count") != NULL);
    unsigned count = 0;
    Method *methods = class_copyMethodList([Shape class], &count);
    // sides, area (class), perimeter, corners, describe, area (category)
    CHECK(count == 6);
    int areas = 0;
    for (unsigned i = 0; i < count; i++) areas += method_getName(methods[i]) == @selector(area);
    CHECK(areas == 2);
    // The category's method comes first, which is why it is the one found.
    int firstArea = -1;
    for (unsigned i = 0; i < count && firstArea < 0; i++) {
        if (method_getName(methods[i]) == @selector(area))
            firstArea = ((int (*)(id, SEL))method_getImplementation(methods[i]))(shape, @selector(area));
    }
    CHECK(firstArea == 2);
    free(methods);

    // A method added to a class in use, after its lookups were cached.
    CHECK([shape sides] == 0 && [square sides] == 4);
    class_replaceMethod([Shape class], @selector(sides), (IMP)late_sides, "i@:");
    CHECK([shape sides] == 12 && [square sides] == 4 && [shape corners] == 12);

    [plain release];
    [square release];
    [shape release];
    return done("categories");
}
