// SPDX-License-Identifier: Apache-2.0
// description of values with many digits.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_description_long(_ r: Recorder) {
    r.record("fraction", dec("-0.12345678901234567890123456789012345678").description)
    r.record("integer", dec("99999999999999999999999999999999999999").description)
    r.record("zero", dec("-0.00").description)
}
