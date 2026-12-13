// SPDX-License-Identifier: Apache-2.0
// pow past the range and past the precision (U14).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_pow_overflow_and_precision(_ r: Recorder) {
    let big = pow(Decimal(10), 200)
    r.record("big_isNaN", big.isNaN)
    r.record("big", big.description)
    r.record("precise", pow(dec("1.0000000001"), 7).description)
    r.record("third", pow(Decimal(1) / 3, 2).description)
}
