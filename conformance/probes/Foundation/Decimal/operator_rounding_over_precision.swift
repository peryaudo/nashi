// SPDX-License-Identifier: Apache-2.0
// A product of more than 38 digits is rounded by the operator.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_operator_rounding_over_precision(_ r: Recorder) {
    let a = dec("12345678901234567891")
    r.record("product", (a * a).description)
    r.record("sum", (dec("1e38") + 1).description)
    r.record("half", (dec("10000000000000000000000000000000000000") + dec("0.5")).description)
}
