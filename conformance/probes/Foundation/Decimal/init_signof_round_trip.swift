// SPDX-License-Identifier: Apache-2.0
// A value rebuilt from its own sign, exponent and significand.
import Foundation
import ProbeKit

private let posix = Locale(identifier: "en_US_POSIX")
private func dec(_ s: String) -> Decimal { Decimal(string: s, locale: posix)! }

func probe_Foundation_Decimal_init_signof_round_trip(_ r: Recorder) {
    for (i, x) in [dec("-12.5"), dec("300"), dec("0.007")].enumerated() {
        let rebuilt = Decimal(sign: x.sign, exponent: x.exponent, significand: x.significand)
        r.record("case\(i)", rebuilt.description)
        r.record("case\(i)_signof", Decimal(signOf: x, magnitudeOf: x).description)
    }
}
