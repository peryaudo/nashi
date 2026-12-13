// SPDX-License-Identifier: Apache-2.0
// Arithmetic past the limits with other operands.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_operator_limits(_ r: Recorder) {
    let big = dec("1e100")
    r.record("product", (big * big).description)
    let small = dec("1e-100")
    r.record("small_product", (small * small).description)
    r.record("difference", (Decimal.leastFiniteMagnitude - Decimal.greatestFiniteMagnitude).description)
}
