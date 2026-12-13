// SPDX-License-Identifier: Apache-2.0
// magnitude through generic Numeric and SignedNumeric code.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_numeric_magnitude_generic(_ r: Recorder) {
    func flip<T: SignedNumeric>(_ x: T) -> T { -x }
    r.record("negated", flip(dec("2.5")).description)
    r.record("negated_zero", flip(Decimal.zero).description)
    r.record("negated_nan", flip(Decimal.nan).isNaN)
    r.record("magnitude", dec("-1.5").magnitude.description)
}
