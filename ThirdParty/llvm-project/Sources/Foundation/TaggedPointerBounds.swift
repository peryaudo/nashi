// SPDX-License-Identifier: Apache-2.0 WITH LLVM-exception
// Part of the LLVM Project, under the Apache License v2.0 with LLVM Exceptions.
// See https://llvm.org/LICENSE.txt for license information.
//
// Which numbers, strings and dates iOS holds in a tagged pointer. Adapted from swiftlang/llvm-project, tag
// swift-6.4.3-RELEASE, the data formatters of LLDB: the lengths and the alphabet of a string from
// `NSTaggedString_SummaryProvider` of `lldb/source/Plugins/Language/ObjC/NSString.cpp`, and the types
// of an integer, with the four bits that hold the type, from `NSNumberSummaryProvider` and the bits of
// a date from `decodeTaggedTimeInterval` and `decodeExponent` of
// `lldb/source/Plugins/Language/ObjC/Cocoa.cpp`. Changed by Nashi: written in Swift, and turned from
// reading a tagged pointer into asking whether one can hold a value.

internal enum TaggedPointerBounds {
    /// The bits of an integer's payload that hold its type.
    private static let typeBits = 4
    /// The longest strings of characters of eight, six and five bits.
    private static let longestUnpacked = 7
    private static let longestSixBit = 9
    private static let longestFiveBit = 11
    /// The characters of six bits by their codes; those of five bits are the first half.
    private static let alphabet = Array("eilotrm.apdnsIc ufkMShjTRxgC4013bDNvwyUL2O856P-B79AFKEWV_zGJ/HYX".utf8)

    /// Whether numbers of this Objective-C type encoding are held as integers: char, short, int,
    /// long and long long.
    static func holdIntegers(encodedAs encoding: CChar) -> Bool {
        "csilq".utf8.contains(UInt8(bitPattern: encoding))
    }

    /// Whether the integer fits beside its type in a payload of `payloadBits` bits.
    static func hold(_ integer: Int64, payloadBits: Int) -> Bool {
        let bound = Int64(1) << (payloadBits - typeBits - 1)
        return integer >= -bound && integer < bound
    }

    /// Whether the seconds of a date since the reference date fit, whose exponent has seven bits with a
    /// sign there instead of eleven. Zero has codes of its own, one of which is that of the number all
    /// of whose bits would be 0, which thus does not fit.
    static func hold(date seconds: Double) -> Bool {
        let bias = 0x3EF
        let exponent = Int(seconds.exponentBitPattern) - bias
        return seconds == 0
            || ((-64..<64).contains(exponent) && !(exponent == 0 && seconds.significandBitPattern == 0 && seconds.sign == .plus))
    }

    /// Whether the characters of a string, in UTF-8, fit.
    static func hold(_ text: [UInt8]) -> Bool {
        text.allSatisfy { $0 != 0 && $0 < 0x80 }
            && (text.count <= longestUnpacked
                || (text.count <= longestSixBit && text.allSatisfy(alphabet.contains))
                || (text.count <= longestFiveBit && text.allSatisfy(alphabet[..<32].contains)))
    }
}
