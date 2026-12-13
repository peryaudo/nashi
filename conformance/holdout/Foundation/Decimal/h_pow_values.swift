// SPDX-License-Identifier: Apache-2.0
// pow with other inputs.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_pow_values(_ r: Recorder) {
    r.record("a", pow(Decimal(7), 12).description)
    r.record("b", pow(dec("-0.5"), 5).description)
    r.record("c", pow(Decimal(4), -2).description)
    r.record("d", pow(dec("1e-70"), 2).description)
    r.record("e", pow(dec("999999999999999999999"), 2).description)
}
