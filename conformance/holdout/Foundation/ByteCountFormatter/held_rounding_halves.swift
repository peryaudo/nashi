// SPDX-License-Identifier: Apache-2.0
// Halves at the last shown digit, other values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_rounding_halves(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [3_250_000, 3_750_000, 2_005_000_000, 2_035_000_000, 4_500]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
