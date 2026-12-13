// SPDX-License-Identifier: Apache-2.0
// init?(exactly:) of Int128 values (U15).
import Foundation
import ProbeKit

private func text(_ x: Decimal?) -> String? { x.map { $0.description } }

func probe_Foundation_Decimal_init_exactly_int128(_ r: Recorder) {
    let ten_to_38: Int128 = Int128(10_000_000_000_000_000_000) * Int128(10_000_000_000_000_000_000)
    r.record("ten_to_38", text(Decimal(exactly: ten_to_38)))
    let max: Int128 = Int128.max
    r.record("max", text(Decimal(exactly: max)))
    let min: Int128 = Int128.min
    r.record("min", text(Decimal(exactly: min)))
}
