// SPDX-License-Identifier: Apache-2.0
// Forced casts from Any holding an NSDecimalNumber (_forceBridgeFromObjectiveC) and from a Decimal to NSDecimalNumber.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")

func probe_Foundation_Decimal_bridge_any_forced(_ r: Recorder) {
    let object: Any = NSDecimalNumber(string: "-4.25", locale: posix)
    let value = object as! Decimal
    r.record("value", value.description)
    let boxed: Any = Decimal(8)
    r.record("back", (boxed as? NSDecimalNumber)?.stringValue)
}
