// SPDX-License-Identifier: Apache-2.0
// description of NaN and of the value parsed from "-0" (U1).
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_description_nan_and_minus_zero(_ r: Recorder) {
    r.record("nan", Decimal.nan.description)
    r.record("minus_zero", text(Decimal(string: "-0", locale: posix)))
}
