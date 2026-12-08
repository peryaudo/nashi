// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsdate: the class by type only, as
// `Date.ReferenceType` (docs/spec/Foundation/Date.md, "Declarations"). The page lists the
// conformance to `NSCopying`, which `ReferenceConvertible.ReferenceType` requires. A date cannot
// change, and its copy is the receiver itself (docs/spec/Foundation/Date.md, `nsdate_copy_same_object`).
// The other members of the class belong to an area of its own and are not declared.

import ObjectiveC
import FoundationEssentials

@objc(NSDate)
open class NSDate: NSObject, NSCopying {
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        self
    }
}
