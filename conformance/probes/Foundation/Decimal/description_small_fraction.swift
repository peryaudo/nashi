// SPDX-License-Identifier: Apache-2.0
// description of a fraction with leading zeros after the separator (U1).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_description_small_fraction(_ r: Recorder) {
    r.record("e_minus_5", dec("0.00001").description)
    r.record("negative", dec("-0.000000000000000000000001").description)
}
