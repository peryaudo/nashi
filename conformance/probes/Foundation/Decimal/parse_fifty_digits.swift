// SPDX-License-Identifier: Apache-2.0
// An integer of 50 digits (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_fifty_digits(_ r: Recorder) {
    let inputs = ["12345678901234567890123456789012345678901234567890", "99999999999999999999999999999999999999999999999999"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
