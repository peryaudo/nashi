// SPDX-License-Identifier: Apache-2.0
// U18/U22: both includesCount and includesUnit false.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_parts_both_excluded(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesCount = false
    f.includesUnit = false
    let textCounts: [Int64] = [0, 1, 1_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
