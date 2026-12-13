// SPDX-License-Identifier: Apache-2.0
// Multiplying by radix raises the value by one decimal place.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_constants_radix_shift(_ r: Recorder) {
    r.record("shifted", (dec("0.007") * Decimal(Decimal.radix)).description)
}
