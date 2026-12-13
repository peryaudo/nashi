// SPDX-License-Identifier: Apache-2.0
// distance(to:), advanced(by:) and stride with other values.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_h_strideable_values(_ r: Recorder) {
    r.record("distance", dec("-4.5").distance(to: dec("10")).description)
    r.record("advanced", dec("-4.5").advanced(by: dec("0.125")).description)
    r.record("stride", stride(from: dec("2"), to: dec("3"), by: dec("0.3")).map { $0.description })
}
