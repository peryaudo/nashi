// SPDX-License-Identifier: Apache-2.0
// Generic Numeric code over other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_numeric_generic_sum(_ r: Recorder) {
    func dot<T: Numeric>(_ a: [T], _ b: [T]) -> T { zip(a, b).reduce(.zero) { $0 + $1.0 * $1.1 } }
    func negated<T: SignedNumeric>(_ x: T) -> T { var y = x; y.negate(); return y }
    let v = dot([dec("0.5"), dec("4")], [dec("8"), dec("-0.25")])
    r.record("dot", v.description)
    r.record("negated", negated(dec("-6.5")).description)
    r.record("magnitude", dec("-6.5").magnitude.description)
}
