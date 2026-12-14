// SPDX-License-Identifier: Apache-2.0
// Small counts, memory style, default settings.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_small_counts_memory(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    let textCounts: [Int64] = [5, 640, 1001, 1100, 2047, 2048, 65_536]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
