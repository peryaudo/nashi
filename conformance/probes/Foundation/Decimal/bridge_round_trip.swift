// SPDX-License-Identifier: Apache-2.0
// A Decimal bridged there and back (_bridgeToObjectiveC, _unconditionallyBridgeFromObjectiveC).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_bridge_round_trip(_ r: Recorder) {
    for (i, s) in ["0", "-0.000125", "98765432109876543210", "1e100"].enumerated() {
        let back = (dec(s) as NSDecimalNumber) as Decimal
        r.record("case\(i)", back.description)
    }
}
