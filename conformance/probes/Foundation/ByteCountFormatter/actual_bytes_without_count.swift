// SPDX-License-Identifier: Apache-2.0
// U20: includesActualByteCount with includesCount false.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_actual_bytes_without_count(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesActualByteCount = true
    f.includesCount = false
    let textCounts: [Int64] = [1, 1500, 722_842]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
