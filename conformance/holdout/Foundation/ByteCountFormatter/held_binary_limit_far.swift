// SPDX-License-Identifier: Apache-2.0
// Nonadaptive binary MB and adaptive KB farther from the signed endpoints.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_binary_limit_far(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    let offsets: [Int64] = [3072, 7680, 3_145_728, 1 << 35, 1 << 50, 3 << 60]
    let low: [Int64] = offsets.map { Int64.min + $0 }
    let high: [Int64] = offsets.map { Int64.max - $0 }
    f.allowedUnits = .useKB
    r.record("kbLow", low.map { f.string(fromByteCount: $0) })
    r.record("kbHigh", high.map { f.string(fromByteCount: $0) })
    f.allowedUnits = .useMB
    f.isAdaptive = false
    r.record("mbLow", low.map { f.string(fromByteCount: $0) })
    r.record("mbHigh", high.map { f.string(fromByteCount: $0) })
}
