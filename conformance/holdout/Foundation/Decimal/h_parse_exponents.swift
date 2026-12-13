// SPDX-License-Identifier: Apache-2.0
// Parsing exponent forms.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_h_parse_exponents(_ r: Recorder) {
    let inputs = ["-4E2", "6e-5", "9e", "3e+0", "25e126", "1e-200", "0e999"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
