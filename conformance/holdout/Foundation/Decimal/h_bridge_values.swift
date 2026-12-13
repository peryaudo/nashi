// SPDX-License-Identifier: Apache-2.0
// The bridge with other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_h_bridge_values(_ r: Recorder) {
    let n = dec("-0.0625") as NSDecimalNumber
    r.record("string", n.stringValue)
    r.record("back", (n as Decimal).description)
    let fromInt = (NSNumber(value: 12) as Any) as? Decimal
    r.record("from_int_number", text(fromInt))
    let object: Any = NSDecimalNumber(string: "1e20", locale: posix)
    r.record("forced", (object as! Decimal).description)
    r.record("hashable_equal", AnyHashable(dec("2.5")) == AnyHashable(NSDecimalNumber(string: "2.5", locale: posix)))
}
