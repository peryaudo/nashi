// SPDX-License-Identifier: Apache-2.0
// U19: includesActualByteCount, decimal.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_actual_bytes_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesActualByteCount = true
    let textCounts: [Int64] = [0, 1, 999, 1000, 1500, 722_842, 1_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
