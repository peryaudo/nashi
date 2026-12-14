// SPDX-License-Identifier: Apache-2.0
// U15: halves at the last shown digit of gigabytes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_rounding_half_giga(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [1_005_000_000, 1_015_000_000, 1_025_000_000, -1_005_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
