// SPDX-License-Identifier: Apache-2.0
// Shared by Foundation's serializer and FoundationEssentials' Codable plist APIs.
// See docs/spec/Foundation/PropertyList.md for the declaration and oracle evidence.

#ifndef _NASHI_PROPERTY_LIST_FORMAT_H_
#define _NASHI_PROPERTY_LIST_FORMAT_H_

#include <objc/NSObjCRuntime.h>

typedef enum __attribute__((enum_extensibility(open), swift_private)) NSPropertyListFormat : NSUInteger NSPropertyListFormat;
enum NSPropertyListFormat : NSUInteger {
    NSPropertyListOpenStepFormat __attribute__((swift_name("openStep"))) = 1,
    NSPropertyListXMLFormat_v1_0 __attribute__((swift_name("xml"))) = 100,
    NSPropertyListBinaryFormat_v1_0 __attribute__((swift_name("binary"))) = 200,
};

#endif
