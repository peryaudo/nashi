// SPDX-License-Identifier: Apache-2.0
// Nonadaptive binary MB from Int64.max downwards.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_mb_nonadaptive_positive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useMB
    f.isAdaptive = false
    let counts: [Int64] = [
        Int64.max - 0,
        Int64.max - 1,
        Int64.max - 524287,
        Int64.max - 524288,
        Int64.max - 524289,
        Int64.max - 1048576,
        Int64.max - 1572864,
        Int64.max - 1073741824,
        Int64.max - 1099511627776,
        Int64.max - 4503599627370496,
        Int64.max - 2305843009213693952,
    ]
    r.record("text", counts.map { f.string(fromByteCount: $0) })
}
