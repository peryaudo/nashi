// SPDX-License-Identifier: Apache-2.0
// init(signOf:magnitudeOf:) with other inputs.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_init_signof_values(_ r: Recorder) {
    r.record("a", Decimal(signOf: dec("-0.5"), magnitudeOf: dec("400")).description)
    r.record("b", Decimal(signOf: dec("0.5"), magnitudeOf: dec("-0.03")).description)
    r.record("c", Decimal(signOf: Decimal.nan, magnitudeOf: -8).description)
}
