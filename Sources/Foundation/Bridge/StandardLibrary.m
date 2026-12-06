// SPDX-License-Identifier: Apache-2.0
// What the Swift standard library asks of Foundation, beyond the documented members of
// NSString and NSArray, before it hands one of its own objects to Objective-C. Each entry is
// read from the standard library's sources (swiftlang/swift, stdlib/public): the file named
// beside it states what is sent and what answer means what.

#import <Foundation/NSArray.h>
#import <Foundation/NSString.h>
#import "Collections.h"
#include <objc/runtime.h>

// stubs/SwiftNativeNSXXXBase.mm.gyb: the library makes the classes of these six names the
// superclasses of its own string, array, dictionary, set and enumerator classes, the first
// time a value is bridged, and bridges nothing unless all six exist. NSString, NSArray,
// NSMutableArray, NSDictionary and NSEnumerator are declared in their headers. NSSet is only the
// class: no header declares it and it adds no method to its superclass, until it is implemented.
@interface NSSet : NSObject
@end
@implementation NSSet
@end

// core/StringBridge.swift (_StringSelectorHolder) and core/StringStorageBridge.swift.
@implementation NSObject (NashiSwiftStandardLibrary)

// Sent to the argument of -isEqual: of a bridged String: whether it is a string at all.
- (BOOL)isNSString__ {
    return NO;
}

@end

@implementation NSString (NashiSwiftStandardLibrary)

- (BOOL)isNSString__ {
    return YES;
}

// The string as a tagged pointer, or nil when there is none: Nashi's runtime has no tagged
// pointer strings, and the library then makes an object of its own.
+ (id)newTaggedNSStringWithASCIIBytes_:(const char *)bytes length_:(NSInteger)length {
    return nil;
}

// The contents as contiguous ASCII or UTF-16 that stay where they are, or NULL when the
// string has no such storage; the library then reads through the primitive methods. A string
// that is known only by its primitive methods has none.
- (const char *)_fastCStringContents:(BOOL)nullTerminationRequired {
    return NULL;
}

- (const unichar *)_fastCharacterContents {
    return NULL;
}

@end

// stubs/FoundationHelpers.mm: the hash of a bridged String is CoreFoundation's, which the
// library finds by these names in the process. It calls CFStringGetTypeID once, to keep the
// number for comparing it with what CFGetTypeID answers, which none of its callers on this
// target asks for; the number is one of Nashi's own. The two hashes are those of NSString
// (NSString.m): of a string of ASCII bytes, and of a string object read through the
// primitive methods of NSString, by NSString's own method, since the library calls this
// function from the `hash` of its own string class.
OBJC_EXPORT unsigned long CFStringGetTypeID(void);
unsigned long CFStringGetTypeID(void) {
    return 7;
}

OBJC_EXPORT unsigned long CFStringHashCString(const uint8_t *bytes, long length);
unsigned long CFStringHashCString(const uint8_t *bytes, long length) {
    return _NashiHashOfASCII(bytes, (NSUInteger)length);
}

OBJC_EXPORT unsigned long CFStringHashNSString(id string);
unsigned long CFStringHashNSString(id string) {
    NSUInteger (*hash)(id, SEL) = (NSUInteger (*)(id, SEL))class_getMethodImplementation([NSString class], @selector(hash));
    return hash(string, @selector(hash));
}
