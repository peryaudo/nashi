// SPDX-License-Identifier: Apache-2.0
// Bridging an array of NSDecimalNumber to [Decimal] with `as?` (_conditionallyBridgeFromObjectiveC).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")

func probe_Foundation_Decimal_bridge_array_cast(_ r: Recorder) {
    let objects: [Any] = [NSDecimalNumber(string: "1", locale: posix), NSDecimalNumber(string: "2.5", locale: posix)]
    r.record("values", (objects as? [Decimal])?.map { $0.description })
}
