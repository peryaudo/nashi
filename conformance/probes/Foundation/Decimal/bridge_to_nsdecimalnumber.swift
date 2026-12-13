// SPDX-License-Identifier: Apache-2.0
// Bridging a Decimal with `as` (_bridgeToObjectiveC) (U11).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_bridge_to_nsdecimalnumber(_ r: Recorder) {
    let n = dec("1.5") as NSDecimalNumber
    r.record("class", String(describing: type(of: n)))
    r.record("string", n.stringValue)
    r.record("double", n.doubleValue)
}
