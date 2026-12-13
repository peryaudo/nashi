// SPDX-License-Identifier: Apache-2.0
// The two initializers of String that fill a format string from arguments,
// https://developer.apple.com/documentation/swift/string/init(format:_:) and
// https://developer.apple.com/documentation/swift/string/init(format:arguments:), with the
// specifiers of
// https://developer.apple.com/library/archive/documentation/Cocoa/Conceptual/Strings/Articles/formatSpecifiers.html
// (docs/spec/Foundation/String.md, "Format initializers"): those of printf, which the C library
// formats one at a time (StringFormatSupport.m), `%@` for the description of an object, `%C` and `%S` for UTF-16, and
// `n$` for an argument by its position. A width on `%@` is not applied and a specifier the
// format ends in is left out, as that memo says. Locale-aware numbers use LocalizedFormatNumber.

import ObjectiveC
import Glibc
import FoundationEssentials

extension String {
    public init(format: String, _ arguments: any CVarArg...) {
        self = String.filled(format, from: arguments)
    }

    public init(format: String, arguments: [any CVarArg]) {
        self = String.filled(format, from: arguments)
    }

    // https://developer.apple.com/documentation/swift/string/init(format:locale:_:)
    public init(format: String, locale: Locale?, _ arguments: any CVarArg...) {
        self = String.filled(format, from: arguments, locale: locale)
    }

    // https://developer.apple.com/documentation/swift/string/init(format:locale:arguments:)
    public init(format: String, locale: Locale?, arguments: [any CVarArg]) {
        self = String.filled(format, from: arguments, locale: locale)
    }

    /// The printf conversions that the C library formats, each from one argument.
    private static let conversionsOfC = Set("diouxXcsfFeEgGaAp".utf8)

    /// The conversions the specifiers page lists under a second, capital name, which the C
    /// library does not format.
    private static let olderNames: [UInt8: UInt8] = [
        UInt8(ascii: "D"): UInt8(ascii: "d"), UInt8(ascii: "U"): UInt8(ascii: "u"), UInt8(ascii: "O"): UInt8(ascii: "o"),
    ]

    internal static func description(ofObjectAt word: Int) -> String {
