// SPDX-License-Identifier: Apache-2.0
// Digits outside ASCII (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_arabic_indic_digits(_ r: Recorder) {
    let inputs = ["١٢", "１２"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
