// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nsdate: the class by type only, as
// `Date.ReferenceType` (docs/spec/Foundation/Date.md, "Declarations"). The page lists the
// conformance to `NSCopying`, which `ReferenceConvertible.ReferenceType` requires; the members of
// the class belong to an area of its own and are not declared.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSDate)
open class NSDate: NSObject, NSCopying {
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSDate.copy(with:)")
    }
}
