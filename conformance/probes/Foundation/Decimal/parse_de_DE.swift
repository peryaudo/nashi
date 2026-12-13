// SPDX-License-Identifier: Apache-2.0
// The German decimal and grouping separators (U2).
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_de_DE(_ r: Recorder) {
    let inputs = ["1,5", "1.5", "1.234,5", "1234,5"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: Locale(identifier: "de_DE"))))
    }
}
