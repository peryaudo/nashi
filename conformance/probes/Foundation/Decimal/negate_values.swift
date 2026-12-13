// SPDX-License-Identifier: Apache-2.0
// negate() of ordinary values, twice.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_negate_values(_ r: Recorder) {
    var x = dec("12.5")
    x.negate()
    r.record("once", x.description)
    x.negate()
    r.record("twice", x.description)
}
