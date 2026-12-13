// SPDX-License-Identifier: Apache-2.0
// Text after a number, and no number at all (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_trailing_text(_ r: Recorder) {
    let inputs = ["12abc", "abc", "", "-", "."]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
