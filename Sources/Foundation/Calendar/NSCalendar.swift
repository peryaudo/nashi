// SPDX-License-Identifier: Apache-2.0
// https://developer.apple.com/documentation/foundation/nscalendar: the class by type only, as
// `Calendar.ReferenceType` (docs/spec/Foundation/Calendar.md, "On the target"). The page lists
// the conformance to `NSCopying`, which `ReferenceConvertible.ReferenceType` requires; the other
// members of the class belong to an area of its own and are not declared.

import ObjectiveC
import FoundationEssentials
internal import NashiRuntime

@objc(NSCalendar)
open class NSCalendar: NSObject, NSCopying {
    @objc(copyWithZone:)
    open func copy(with zone: NSZone? = nil) -> Any {
        nashiUnimplemented("NSCalendar.copy(with:)")
    }
}
