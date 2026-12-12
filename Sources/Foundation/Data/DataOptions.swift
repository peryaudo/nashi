// SPDX-License-Identifier: Apache-2.0
// The older names of constants of the option sets of NSData, from the pages below
// https://developer.apple.com/documentation/foundation/nsdata/readingoptions and
// https://developer.apple.com/documentation/foundation/nsdata/writingoptions, each equal to the
// name that took its place (docs/spec/Foundation/ValueClasses.md, O2), and
// https://developer.apple.com/documentation/foundation/nsdata/writingoptions/completefileprotectionwhenuserinactive
// with its recorded raw value (O1). The other constants are those of the C types
// (ThirdParty/swift-foundation/README.md, `data-option-aliases`).

import FoundationEssentials

extension NSData.ReadingOptions {
    @available(iOS, introduced: 2.0, deprecated: 27.3, renamed: "mappedIfSafe")
    public static var dataReadingMapped: NSData.ReadingOptions {
        .mappedIfSafe
    }

    @available(iOS, introduced: 2.0, deprecated: 27.3, renamed: "mappedIfSafe")
    public static var mappedRead: NSData.ReadingOptions {
        .mappedIfSafe
    }

    @available(iOS, introduced: 2.0, deprecated: 27.3, renamed: "uncached")
    public static var uncachedRead: NSData.ReadingOptions {
        .uncached
    }
}

extension NSData.WritingOptions {
    @available(iOS, introduced: 2.0, deprecated: 27.3, renamed: "atomic")
    public static var atomicWrite: NSData.WritingOptions {
        .atomic
    }

    @available(iOS 17.0, *)
    public static var completeFileProtectionWhenUserInactive: NSData.WritingOptions {
        NSData.WritingOptions(rawValue: 0x5000_0000)
    }
}
