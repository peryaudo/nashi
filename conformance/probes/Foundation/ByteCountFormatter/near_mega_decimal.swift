// SPDX-License-Identifier: Apache-2.0
// U6: counts at the step to the second unit, decimal style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_near_mega_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [999_499, 999_500, 999_999, 1_000_000, 1_048_575, 1_048_576]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
