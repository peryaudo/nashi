// SPDX-License-Identifier: Apache-2.0
// Binary KB several whole KB and more below Int64.max.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_kb_far_positive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    let counts: [Int64] = [
        Int64.max - 2048,
        Int64.max - 2560,
        Int64.max - 4096,
        Int64.max - 10240,
        Int64.max - 1048576,
        Int64.max - 1049088,
        Int64.max - 1073741824,
        Int64.max - 1099511627776,
        Int64.max - 4503599627370496,
        Int64.max - 1152921504606846976,
        Int64.max - 2305843009213693952,
    ]
    r.record("text", counts.map { f.string(fromByteCount: $0) })
}
