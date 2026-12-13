// SPDX-License-Identifier: Apache-2.0
// Exponents at and past the range of a signed byte (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_large_exponent(_ r: Recorder) {
    let inputs = ["1e127", "1e128", "1e165", "1e200", "1e-128", "1e-129"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
