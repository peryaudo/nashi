// SPDX-License-Identifier: Apache-2.0
// Larger units with non-round values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_large_counts_mixed(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [7_340_000_000, 52_100_000_000_000, 3_210_000_000_000_000, 4_560_000_000_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
    f.countStyle = .memory
    let memoryCounts: [Int64] = [7_340_000_000, 52_100_000_000_000, 3_210_000_000_000_000]
    r.record("memory", memoryCounts.map { f.string(fromByteCount: $0) })
}
