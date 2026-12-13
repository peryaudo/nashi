// SPDX-License-Identifier: Apache-2.0
// magnitude of negative, positive, zero and NaN.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_magnitude_values(_ r: Recorder) {
    r.record("negative", dec("-1.5").magnitude.description)
    r.record("positive", dec("1.5").magnitude.description)
    r.record("zero", Decimal(0).magnitude.description)
    r.record("nan", Decimal.nan.magnitude.isNaN)
    r.record("least", Decimal.leastFiniteMagnitude.magnitude == Decimal.greatestFiniteMagnitude)
}
