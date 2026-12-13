// SPDX-License-Identifier: Apache-2.0
// Forced cast of the greatest magnitude bridged to AnyObject (_forceBridgeFromObjectiveC).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_bridge_forced_extreme(_ r: Recorder) {
    let object: AnyObject = Decimal.greatestFiniteMagnitude as NSDecimalNumber
    let value = object as! Decimal
    r.record("same", value == Decimal.greatestFiniteMagnitude)
}
