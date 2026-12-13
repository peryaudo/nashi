// SPDX-License-Identifier: Apache-2.0
// Forced cast of an array of NSDecimalNumber to [Decimal] (_forceBridgeFromObjectiveC).
import Foundation
import ProbeKit

func probe_Foundation_Decimal_bridge_array_forced(_ r: Recorder) {
    let objects: [Any] = [NSDecimalNumber(string: "5e-1"), NSDecimalNumber(string: "-7e3")]
    r.record("values", (objects as! [Decimal]).map { $0.description })
}
