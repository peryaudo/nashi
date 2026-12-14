// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsnull: one object, made the first time it
// is asked for and never let go (D46, Z1). Allocating the class answers that object, so
// `NSNull()` in Swift is it too; it is its own copy (Z4), equal to itself alone by the root
// class's identity (Z2, Z3), and described as `<null>` (Z5).

#import <Foundation/NSKeyValueCoding.h>
#import <Foundation/NSNull.h>
#import <Foundation/NSString.h>
#include <objc/runtime.h>
#include <pthread.h>

static pthread_once_t nullOnce = PTHREAD_ONCE_INIT;
static NSNull *null;
static NSString *nullDescription;

static void makeNull(void) {
    null = (NSNull *)class_createInstance([NSNull class], 0);
    static const unichar units[] = {'<', 'n', 'u', 'l', 'l', '>'};
    nullDescription = [[NSString alloc] initWithCharacters:units length:sizeof units / sizeof *units];
}

@implementation NSNull

+ (instancetype)allocWithZone:(struct _NSZone *)zone {
    if (self == [NSNull class]) {
        pthread_once(&nullOnce, makeNull);
        return [null retain];
    }
    return [super allocWithZone:zone];
}

+ (NSNull *)null {
    pthread_once(&nullOnce, makeNull);
    return null;
}

- (id)copyWithZone:(NSZone *)zone {
    return [self retain];
}

// NSSet.md Z9: NSNull answers with null even for a key that names an accessor.
- (id)valueForKey:(NSString *)key {
    return self;
}

- (id)valueForUndefinedKey:(NSString *)key {
    return self;
}

- (NSString *)description {
    return nullDescription;
}

@end
