// SPDX-License-Identifier: Apache-2.0
// U6: each larger unit and Int64.max, decimal style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_large_counts_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [1_000_000_000, 1_073_741_824, 1_000_000_000_000, 1_099_511_627_776, 1_000_000_000_000_000, 1_125_899_906_842_624, 1_000_000_000_000_000_000, 1_152_921_504_606_846_976, Int64.max]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
