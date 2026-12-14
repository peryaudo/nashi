// SPDX-License-Identifier: Apache-2.0
// U6/U7: small counts, decimal style, default settings.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_small_counts_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [0, 1, -1, 2, 999, 1000, 1023, 1024, 1025, 1500, 1536]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
