// SPDX-License-Identifier: Apache-2.0
// Parsing with no locale argument (U2).
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_nil_locale(_ r: Recorder) {
    let inputs = ["1.5", "1,5", "1,234", " 7"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s)))
    }
}
