// SPDX-License-Identifier: Apache-2.0
// exponent and significand of integers ending in zeros.
import Foundation
import ProbeKit

private func rep(_ x: Decimal) -> [String: Any] {
    ["description": x.description, "exponent": x.exponent, "significand": x.significand.description, "isNaN": x.isNaN]
}

func probe_Foundation_Decimal_init_integer_representation(_ r: Recorder) {
    let a: Int = 1200
    let b: UInt64 = 10000000000000000000
    r.record("int", rep(Decimal(a)))
    r.record("uint64", rep(Decimal(b)))
}
