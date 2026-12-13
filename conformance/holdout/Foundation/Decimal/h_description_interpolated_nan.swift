// SPDX-License-Identifier: Apache-2.0
// Interpolation of NaN and of a long value.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_description_interpolated_nan(_ r: Recorder) {
    r.record("nan", "\(Decimal.nan)")
    r.record("long", String(describing: dec("98765432109876543210.0123456789012345")))
}
