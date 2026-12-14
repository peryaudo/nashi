// SPDX-License-Identifier: Apache-2.0
// U16: includesCount false leaves the unit text.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_count_excluded(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesCount = false
    let textCounts: [Int64] = [1, 2, 1500, 1_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
