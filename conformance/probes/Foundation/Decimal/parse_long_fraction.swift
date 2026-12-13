// SPDX-License-Identifier: Apache-2.0
// A fraction of more digits than the type holds (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_long_fraction(_ r: Recorder) {
    let inputs = ["0.1234567890123456789012345678901234567890123456789", "1.99999999999999999999999999999999999999999"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
