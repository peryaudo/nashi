// SPDX-License-Identifier: Apache-2.0
// The parenthetical byte count with other counts.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_actual_bytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.includesActualByteCount = true
    let textCounts: [Int64] = [2, 512, 2048, 5_000_000, 12_345_678_901, -5_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
    f.zeroPadsFractionDigits = true
    f.isAdaptive = false
    let paddedCounts: [Int64] = [2048, 5_000_000]
    r.record("padded", paddedCounts.map { f.string(fromByteCount: $0) })
}
