// SPDX-License-Identifier: Apache-2.0
// init?(exactly:) of 64-bit extremes and a small negative (U15).
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_init_exactly_64_bit(_ r: Recorder) {
    let uint64_max: UInt64 = UInt64.max
    r.record("uint64_max", text(Decimal(exactly: uint64_max)))
    let int64_min: Int64 = Int64.min
    r.record("int64_min", text(Decimal(exactly: int64_min)))
    let int8_minus_one: Int8 = -1
    r.record("int8_minus_one", text(Decimal(exactly: int8_minus_one)))
}
