// SPDX-License-Identifier: Apache-2.0
// The initializer of String from UTF-16 code units,
// https://developer.apple.com/documentation/swift/string/init(utf16codeunits:count:). As the
// overlay of Apple's official OSS has it (swiftlang/swift, release 5.4,
// stdlib/public/Darwin/Foundation/NSStringAPI.swift), the String is the one of the NSString that
// init(characters:length:) makes of the same units.

extension String {
    public init(utf16CodeUnits: UnsafePointer<unichar>, count: Int) {
        self = NSString(characters: utf16CodeUnits, length: count) as String
    }
}
