// SPDX-License-Identifier: Apache-2.0
// A grouped number with the en_US locale (U2).
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_en_US_grouping(_ r: Recorder) {
    let inputs = ["1,234.5", "1,5", "1.5"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: Locale(identifier: "en_US"))))
    }
}
