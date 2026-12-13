// SPDX-License-Identifier: Apache-2.0
// Leading and trailing white space (U2).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_parse_surrounding_space(_ r: Recorder) {
    let inputs = [" 12", "12 ", "\t12", "\n12", "1 2"]
    for (i, s) in inputs.enumerated() {
        r.record("case\(i)", text(Decimal(string: s, locale: posix)))
    }
}
