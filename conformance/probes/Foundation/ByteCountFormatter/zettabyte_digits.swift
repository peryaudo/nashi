// SPDX-License-Identifier: Apache-2.0
// U12: fraction digits of small values in .useZB and .useYBOrHigher.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_zettabyte_digits(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useZB
    let zbCounts: [Int64] = [1, 1_000_000_000_000_000_000, 3_500_000_000_000_000_000, Int64.max]
    r.record("zb", zbCounts.map { f.string(fromByteCount: $0) })
    f.allowedUnits = .useYBOrHigher
    let ybCounts: [Int64] = [1, 1_000_000_000_000_000_000, 3_500_000_000_000_000_000, Int64.max]
    r.record("yb", ybCounts.map { f.string(fromByteCount: $0) })
}
