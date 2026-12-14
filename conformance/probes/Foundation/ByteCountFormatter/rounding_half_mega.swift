// SPDX-License-Identifier: Apache-2.0
// U15: halves at the last shown digit of megabytes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_rounding_half_mega(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [1_250_000, 1_350_000, 2_450_000, -1_250_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
