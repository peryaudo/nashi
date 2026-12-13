// SPDX-License-Identifier: Apache-2.0
// `as?` on NaN both ways (_conditionallyBridgeFromObjectiveC).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_bridge_any_conditional_nan(_ r: Recorder) {
    let object: Any = NSDecimalNumber.notANumber
    r.record("isNaN", (object as? Decimal)?.isNaN)
    let boxed: Any = Decimal.nan
    r.record("back", (boxed as? NSDecimalNumber)?.stringValue)
}
