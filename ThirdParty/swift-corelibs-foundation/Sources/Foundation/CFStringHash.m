// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The hash of a string: of one of more than 96 code units only the first, the middle and the last
// 32 are read. Adapted from swiftlang/swift-corelibs-foundation at the tag swift-6.4.3-RELEASE:
// `__CFStrHashCharacters`, `__CFStrHashEightBit` and `CFStringHashNSString` of
// `Sources/CoreFoundation/CFString.c`. Changed by Nashi: the units that are read are collected
// first and hashed by one function, and the eight-bit text is ASCII. The oracle's answers are in
// docs/spec/Foundation/NSString.md (A10).

#import <Foundation/NSString.h>
#import "Bridge/Collections.h"
#include <stdint.h>

enum { HashedUnits = 96, HashedPart = 32 };

// The hash of a string of `length` units of which `units` holds the ones read: all of them, or,
// of a string of more than HashedUnits units, the first, the middle and the last HashedPart (the
// function _NashiHashOfString below).
static NSUInteger hashOfUnits(const unichar *units, NSUInteger length) {
    NSUInteger count = length <= HashedUnits ? length : HashedUnits;
    NSUInteger result = length, index = 0;
    for (; index + 4 <= count; index += 4) {
        result = result * 67503105U + ((units[index] * 257U + units[index + 1]) * 257U + units[index + 2]) * 257U + units[index + 3];
    }
    for (; index < count; index++) {
        result = result * 257U + units[index];
    }
    return result + (result << (length & 31));
}

NSUInteger _NashiHashOfASCII(const uint8_t *bytes, NSUInteger length) {
    unichar units[HashedUnits];
    if (length <= HashedUnits) {
        for (NSUInteger index = 0; index < length; index++) {
            units[index] = bytes[index];
        }
    } else {
        NSUInteger middle = (length >> 1) - HashedPart / 2;
        for (NSUInteger index = 0; index < HashedPart; index++) {
            units[index] = bytes[index];
            units[HashedPart + index] = bytes[middle + index];
            units[2 * HashedPart + index] = bytes[length - HashedPart + index];
        }
    }
    return hashOfUnits(units, length);
}

NSUInteger _NashiHashOfString(NSString *string) {
    unichar units[HashedUnits];
    NSUInteger length = [string length];
    if (length <= HashedUnits) {
        [string getCharacters:units range:(NSRange){0, length}];
    } else {
        [string getCharacters:units range:(NSRange){0, HashedPart}];
        [string getCharacters:units + HashedPart range:(NSRange){(length >> 1) - HashedPart / 2, HashedPart}];
        [string getCharacters:units + 2 * HashedPart range:(NSRange){length - HashedPart, HashedPart}];
    }
    return hashOfUnits(units, length);
}
