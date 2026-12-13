// SPDX-License-Identifier: Apache-2.0
// pow with ordinary bases and exponents (U14).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_pow_basic(_ r: Recorder) {
    r.record("two_ten", pow(Decimal(2), 10).description)
    r.record("negative_base", pow(Decimal(-3), 3).description)
    r.record("fraction", pow(dec("1.5"), 4).description)
    r.record("one", pow(dec("7.25"), 1).description)
}
