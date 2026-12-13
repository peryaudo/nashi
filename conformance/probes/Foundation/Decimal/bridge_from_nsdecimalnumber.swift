// SPDX-License-Identifier: Apache-2.0
// Bridging an NSDecimalNumber with `as` (_unconditionallyBridgeFromObjectiveC) (U11).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")

func probe_Foundation_Decimal_bridge_from_nsdecimalnumber(_ r: Recorder) {
    let d = NSDecimalNumber(string: "2.5", locale: posix) as Decimal
    r.record("description", d.description)
    let nan = NSDecimalNumber.notANumber as Decimal
    r.record("nan", nan.isNaN)
}
