// SPDX-License-Identifier: Apache-2.0
// The exponent forms (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_exponent_forms(_ r: Recorder) {
    let inputs = ["1e3", "1E-3", "1e", "1e+2", "2.5e1", "1e2.5"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
