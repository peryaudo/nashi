// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 1998-2019, Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See http://swift.org/LICENSE.txt for license information
// See http://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// A model of the hash of a string, which the test program
// Sources/Foundation/String/Tests/Programs/Strings compares with the hash the class answers. Adapted
// from swiftlang/swift-corelibs-foundation at the tag swift-6.4.3-RELEASE: `__CFStrHashCharacters`
// and `HashNextFourUniChars` of `Sources/CoreFoundation/CFString.c`. Changed by Nashi: written in
// Swift, over an array that holds the units that are read.

func modelHash(_ units: [UInt16]) -> UInt {
    let count = units.count
    var sampled = units
    if count > 96 {
        sampled = Array(units[..<32]) + Array(units[((count >> 1) - 16)..<((count >> 1) + 16)]) + Array(units[(count - 32)...])
    }
    // Four units at a time are first joined in 32 bits.
    var result = UInt(count)
    var index = 0
    while index + 4 <= sampled.count {
        let four = sampled[index..<(index + 4)].reduce(UInt32(0)) { $0 &* 257 &+ UInt32($1) }
        result = result &* 67_503_105 &+ UInt(four)
        index += 4
    }
    for unit in sampled[index...] {
        result = result &* 257 &+ UInt(unit)
    }
    return result &+ (result << UInt(count & 31))
}
