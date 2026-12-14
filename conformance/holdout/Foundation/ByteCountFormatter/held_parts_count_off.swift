// SPDX-License-Identifier: Apache-2.0
// includesCount false with other counts and units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_parts_count_off(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.includesCount = false
    let textCounts: [Int64] = [3, 2048, 5_000_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
    f.allowedUnits = .useKB
    let kbCounts: [Int64] = [1, 3_000_000]
    r.record("kb", kbCounts.map { f.string(fromByteCount: $0) })
}
