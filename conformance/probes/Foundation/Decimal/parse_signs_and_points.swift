// SPDX-License-Identifier: Apache-2.0
// A leading sign and a bare or trailing separator (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_signs_and_points(_ r: Recorder) {
    let inputs = ["+5", "-.5", ".5", "5.", "--5", "+-5"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
