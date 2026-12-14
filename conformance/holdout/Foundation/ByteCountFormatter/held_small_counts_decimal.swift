// SPDX-License-Identifier: Apache-2.0
// Small counts, decimal, default settings.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_small_counts_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [3, -3, 512, 998, 1001, 1100, 2047, 2048, 4096]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
