// SPDX-License-Identifier: Apache-2.0
// init?(exactly:) of UInt128 values (U15).
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_init_exactly_uint128(_ r: Recorder) {
    let max: UInt128 = UInt128.max
    r.record("max", text(Decimal(exactly: max)))
    let two_to_64: UInt128 = UInt128(UInt64.max) + 1
    r.record("two_to_64", text(Decimal(exactly: two_to_64)))
    let zero: UInt128 = 0
    r.record("zero", text(Decimal(exactly: zero)))
}
