// SPDX-License-Identifier: Apache-2.0
// The formats of a property list, declared from
// https://developer.apple.com/documentation/foundation/propertylistserialization/propertylistformat,
// whose Objective-C side gives an enumeration of NSUInteger named NSPropertyListFormat. Swift imports
// it as an enumeration that keeps a raw value that is no case's, and the raw values are those the
// oracle recorded (docs/spec/Foundation/PropertyList.md), as are those of the codes of the errors,
// declared from https://developer.apple.com/documentation/foundation/nspropertylistreadcorrupterror and
// the pages of the others, and imported as constants of the type Int.
//
// The class itself is written in Swift (Sources/Foundation/PropertyList/PropertyListSerialization.swift),
// and a C header cannot place a type inside a Swift class: the enumeration has a private Swift spelling
// here, and `PropertyListSerialization.PropertyListFormat` names it there.

#ifndef _FOUNDATION_NSPROPERTYLIST_H_
#define _FOUNDATION_NSPROPERTYLIST_H_

#include <Foundation/NSObject.h>

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSPropertyListFormat : NSUInteger NSPropertyListFormat;
enum NSPropertyListFormat : NSUInteger {
    NSPropertyListOpenStepFormat __attribute__((swift_name("openStep"))) = 1,
    NSPropertyListXMLFormat_v1_0 __attribute__((swift_name("xml"))) = 100,
    NSPropertyListBinaryFormat_v1_0 __attribute__((swift_name("binary"))) = 200,
};

enum : NSInteger {
    NSPropertyListReadCorruptError = 3840,
    NSPropertyListReadUnknownVersionError = 3841,
    NSPropertyListReadStreamError = 3842,
    NSPropertyListWriteStreamError = 3851,
    NSPropertyListWriteInvalidError = 3852,

    NSPropertyListErrorMinimum = 3840,
    NSPropertyListErrorMaximum = 4095,
};

#endif
