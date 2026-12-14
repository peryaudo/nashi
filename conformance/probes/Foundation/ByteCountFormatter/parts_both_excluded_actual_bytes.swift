// SPDX-License-Identifier: Apache-2.0
// U18/U20: both parts off with includesActualByteCount true.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_parts_both_excluded_actual_bytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesCount = false
    f.includesUnit = false
    f.includesActualByteCount = true
    let textCounts: [Int64] = [0, 1, 1500]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
