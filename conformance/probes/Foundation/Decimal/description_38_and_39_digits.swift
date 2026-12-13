// SPDX-License-Identifier: Apache-2.0
// description of integers of 38 and 39 significant digits (U1).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_description_38_and_39_digits(_ r: Recorder) {
    r.record("digits38", dec("12345678901234567890123456789012345678").description)
    r.record("digits39", text(Decimal(string: "123456789012345678901234567890123456789", locale: posix)))
}
