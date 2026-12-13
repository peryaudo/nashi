// SPDX-License-Identifier: Apache-2.0
// String(describing:), String(reflecting:) and interpolation of a Decimal.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_description_interpolation(_ r: Recorder) {
    let x = dec("-12.340")
    r.record("describing", String(describing: x))
    r.record("reflecting", String(reflecting: x))
    r.record("interpolated", "v=\(x)")
}
