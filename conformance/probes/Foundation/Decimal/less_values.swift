// SPDX-License-Identifier: Apache-2.0
// < across signs, exponents and equal values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_less_values(_ r: Recorder) {
    r.record("negative", dec("-2") < dec("-1"))
    r.record("exponent", dec("9e10") < dec("1e11"))
    r.record("equal", dec("1.0") < dec("1"))
    r.record("zero", Decimal(0) < Decimal.leastNonzeroMagnitude)
}
