// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Copyright (c) 2014 - 2017 Apple Inc. and the Swift project authors
// Licensed under Apache License v2.0 with Runtime Library Exception
// See https://swift.org/LICENSE.txt for license information
// See https://swift.org/CONTRIBUTORS.txt for the list of Swift project authors
//
// What a playground shows for an NSDate: the date in the medium style and the time in the short one
// (docs/spec/Foundation/ValueClasses.md, D44). Adapted from swiftlang/swift, tag swift-5.4-RELEASE:
// the extension of NSDate in `stdlib/public/Darwin/Foundation/NSDate.swift`. Changed by Nashi: the
// text is made in the member itself, and the conformance to `_CustomPlaygroundQuickLookable` is not
// declared.

import ObjectiveC
import FoundationEssentials

extension NSDate {
    @available(*, deprecated, message: "NSDate.customPlaygroundQuickLook will be removed in a future Swift version")
    @nonobjc
    public var customPlaygroundQuickLook: PlaygroundQuickLook {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        return .text(formatter.string(from: self as Date))
    }
}
