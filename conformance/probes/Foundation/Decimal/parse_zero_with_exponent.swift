// SPDX-License-Identifier: Apache-2.0
// Zero written with exponents past the range (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_zero_with_exponent(_ r: Recorder) {
    let inputs = ["0e200", "0.0e-200", "-0e5"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
