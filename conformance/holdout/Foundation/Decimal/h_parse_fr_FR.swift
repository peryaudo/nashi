// SPDX-License-Identifier: Apache-2.0
// Parsing with the French separators.
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_h_parse_fr_FR(_ r: Recorder) {
    let inputs = ["2,75", "2.75", "1 234,5"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: Locale(identifier: "fr_FR"))))
    }
}
