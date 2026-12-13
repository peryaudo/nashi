// SPDX-License-Identifier: Apache-2.0
// *= and /= keep a running value.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_compound_multiply_divide(_ r: Recorder) {
    var value = dec("3")
    value *= dec("1.5")
    r.record("after_multiply", value.description)
    value /= dec("7")
    r.record("after_divide", value.description)
}
