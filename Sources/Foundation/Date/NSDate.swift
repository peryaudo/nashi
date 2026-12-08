// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsdate: the class by type only, as
// `Date.ReferenceType` (docs/spec/Foundation/Date.md, "Declarations"). The page lists the
// conformance to `NSCopying`, which `ReferenceConvertible.ReferenceType` requires. A date cannot
// change, and its copy is the receiver itself (docs/spec/Foundation/Date.md, `nsdate_copy_same_object`).
// The other members of the class belong to an area of its own and are not declared; the instant
// is kept for the bridging of `Date` (DateBridging.swift). `NSDate()` holds the current instant,
// as https://developer.apple.com/documentation/foundation/nsdate/init() states. Two dates are
// equal when their instants are, as
// https://developer.apple.com/documentation/foundation/nsdate/isequal(to:) states and the
// simulator shows (docs/spec/Foundation/Date.md, A32); the hash follows that equality.

import ObjectiveC
import FoundationEssentials

@objc(NSDate)
open class NSDate: NSObject, NSCopying {
    internal private(set) var date = Date()

    internal convenience init(_ date: Date) {
        self.init()
        self.date = date
    }

    open override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? NSDate else {
            return false
        }
        return date == other.date
    }

    open override var hash: Int {
        date.hashValue
    }

    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}
