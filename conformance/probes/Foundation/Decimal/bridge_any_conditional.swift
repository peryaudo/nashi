// SPDX-License-Identifier: Apache-2.0
// Casts from Any with `as?` (_conditionallyBridgeFromObjectiveC) (U11).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_bridge_any_conditional(_ r: Recorder) {
    let fromNumber = (NSNumber(value: 1.5) as Any) as? Decimal
    r.record("nsnumber", text(fromNumber))
    let fromDecimalNumber = (NSDecimalNumber(string: "3.75", locale: posix) as Any) as? Decimal
    r.record("nsdecimalnumber", text(fromDecimalNumber))
    r.record("string", text(("1" as Any) as? Decimal))
}
