// SPDX-License-Identifier: Apache-2.0
// Parsing 45 digits.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_h_parse_many_digits(_ r: Recorder) {
    r.record("integer", text(Decimal(string: "555555555555555555555555555555555555555555555", locale: posix)))
    r.record("negative", text(Decimal(string: "-0.000123456789012345678901234567890123456789012", locale: posix)))
}
