// SPDX-License-Identifier: Apache-2.0
// The Core Foundation data types, toll-free bridged with NSData and NSMutableData
// (https://developer.apple.com/documentation/corefoundation/cfdata,
// https://developer.apple.com/documentation/corefoundation/cfmutabledata). A reference and the
// Foundation object made from it are one object. The two classes are Foundation's, which lies
// above this module; CFDataAccess.swift messages the object.

#ifndef NASHI_CFDATA_H
#define NASHI_CFDATA_H

typedef const struct __attribute__((objc_bridge(NSData))) __CFData *CFDataRef __attribute__((swift_attr("@Sendable")));
typedef struct __attribute__((objc_bridge_mutable(NSMutableData))) __CFData *CFMutableDataRef __attribute__((swift_attr("@Sendable")));

#endif
