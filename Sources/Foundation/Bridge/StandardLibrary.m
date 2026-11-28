// SPDX-License-Identifier: Apache-2.0
// What the Swift standard library asks of Foundation, beyond the documented members of
// NSString and NSArray, before it hands one of its own objects to Objective-C. Each entry is
// read from the standard library's sources (swiftlang/swift, stdlib/public): the file named
// beside it states what is sent and what answer means what.

#import <Foundation/NSArray.h>
#import <Foundation/NSString.h>
#import "../Root/NashiUnimplemented.h"

// stubs/SwiftNativeNSXXXBase.mm.gyb: the library makes the classes of these six names the
// superclasses of its own string, array, dictionary, set and enumerator classes, the first
// time a value is bridged, and bridges nothing unless all six exist. NSString and NSArray are
// declared in their headers. The other four are only the classes: no header declares them and
// they add no method to their superclass, until each is implemented.
@interface NSMutableArray : NSArray
@end
@implementation NSMutableArray
@end

@interface NSDictionary : NSObject
@end
@implementation NSDictionary
@end

@interface NSSet : NSObject
@end
@implementation NSSet
@end

@interface NSEnumerator : NSObject
@end
@implementation NSEnumerator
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
// library finds by these names in the process; this is the first of them it calls.
// https://developer.apple.com/documentation/corefoundation/cfstringgettypeid()
OBJC_EXPORT unsigned long CFStringGetTypeID(void);
unsigned long CFStringGetTypeID(void) {
    NASHI_UNIMPLEMENTED("CFStringGetTypeID()");
}
