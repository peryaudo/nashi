// SPDX-License-Identifier: Apache-2.0
// U15: halves at three significant digits, not adaptive.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_rounding_half_nonadaptive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.isAdaptive = false
    let textCounts: [Int64] = [1005, 1015, 10_050, 10_150, 100_500, 101_500, 1_005_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
