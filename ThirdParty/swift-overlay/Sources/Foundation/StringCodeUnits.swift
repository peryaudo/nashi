// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2018 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// The initializer of String from UTF-16 code units,
// https://developer.apple.com/documentation/swift/string/init(utf16codeunits:count:): the String of
// the NSString that init(characters:length:) makes of the same units. Adapted from swiftlang/swift,
// tag swift-5.4-RELEASE: `String.init(utf16CodeUnits:count:)` of
// `stdlib/public/Darwin/Foundation/NSStringAPI.swift`. Changed by Nashi: the object is converted
// with `as`.

extension String {
    public init(utf16CodeUnits: UnsafePointer<unichar>, count: Int) {
        self = NSString(characters: utf16CodeUnits, length: count) as String
    }
}
