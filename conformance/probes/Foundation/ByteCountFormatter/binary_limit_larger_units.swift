// SPDX-License-Identifier: Apache-2.0
// Binary MB and GB near Int64.max, on both sides of a unit's distance from it.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_larger_units(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.zeroPadsFractionDigits = true
    f.allowedUnits = .useMB
    let megaOffsets: [Int64] = [1_048_576, 524_288, 104_858, 52_429, 52_428, 0]
    r.record("mega", megaOffsets.map { f.string(fromByteCount: Int64.max - $0) })
    f.allowedUnits = .useGB
    let gigaOffsets: [Int64] = [1_073_741_824, 10_737_418, 5_368_710, 5_368_708, 0]
    r.record("giga", gigaOffsets.map { f.string(fromByteCount: Int64.max - $0) })
}
