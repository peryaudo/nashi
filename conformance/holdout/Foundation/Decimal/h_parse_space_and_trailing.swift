// SPDX-License-Identifier: Apache-2.0
// Parsing with white space and trailing text.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_h_parse_space_and_trailing(_ r: Recorder) {
    let inputs = ["  -7.5", "7.5  ", "\r8", "8x9", "x8", "0x1A", " "]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
