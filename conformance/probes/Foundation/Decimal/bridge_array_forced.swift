// SPDX-License-Identifier: Apache-2.0
// Forced cast of an array of NSDecimalNumber to [Decimal] (_forceBridgeFromObjectiveC).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")

func probe_Foundation_Decimal_bridge_array_forced(_ r: Recorder) {
    let objects: [Any] = [NSDecimalNumber(string: "0.5", locale: posix), NSDecimalNumber(string: "-7e3", locale: posix)]
    r.record("values", (objects as! [Decimal]).map { $0.description })
}
