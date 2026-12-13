// SPDX-License-Identifier: Apache-2.0
// A sequence of compound assignments.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_compound_sequence(_ r: Recorder) {
    var x = dec("250")
    x -= dec("0.5")
    x *= dec("0.2")
    x /= dec("3")
    x += dec("1")
    r.record("value", x.description)
}
