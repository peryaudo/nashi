// SPDX-License-Identifier: Apache-2.0
// U8: negative counts, decimal.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_negative_counts_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [-2, -999, -1000, -1500, -999_999, -1_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
