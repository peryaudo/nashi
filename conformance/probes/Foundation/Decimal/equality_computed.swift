// SPDX-License-Identifier: Apache-2.0
// == of computed values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_equality_computed(_ r: Recorder) {
    r.record("sum", dec("0.1") + dec("0.2") == dec("0.3"))
    r.record("third", Decimal(1) / 3 * 3 == 1)
    r.record("not_equal", dec("0.3") != dec("0.30000000000000001"))
}
