// SPDX-License-Identifier: Apache-2.0
// includesUnit false with other counts.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_parts_unit_off(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.includesUnit = false
    let textCounts: [Int64] = [3, -2048, 5_500_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
    f.allowedUnits = .useKB
    let kbCounts: [Int64] = [1, 3_000_000_000]
    r.record("kb", kbCounts.map { f.string(fromByteCount: $0) })
}
