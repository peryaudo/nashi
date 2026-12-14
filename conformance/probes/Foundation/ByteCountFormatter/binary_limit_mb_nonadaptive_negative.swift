// SPDX-License-Identifier: Apache-2.0
// Nonadaptive binary MB from Int64.min upwards.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_mb_nonadaptive_negative(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useMB
    f.isAdaptive = false
    let counts: [Int64] = [
        Int64.min + 0,
        Int64.min + 1,
        Int64.min + 524287,
        Int64.min + 524288,
        Int64.min + 524289,
        Int64.min + 1048576,
        Int64.min + 1572864,
        Int64.min + 1073741824,
        Int64.min + 1099511627776,
        Int64.min + 4503599627370496,
        Int64.min + 2305843009213693952,
    ]
    r.record("text", counts.map { f.string(fromByteCount: $0) })
}
