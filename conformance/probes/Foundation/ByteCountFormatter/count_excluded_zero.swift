// SPDX-License-Identifier: Apache-2.0
// U16: includesCount false at zero, nonnumeric on and off.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_count_excluded_zero(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesCount = false
    let onCounts: [Int64] = [0]
    r.record("on", onCounts.map { f.string(fromByteCount: $0) })
    f.allowsNonnumericFormatting = false
    let offCounts: [Int64] = [0]
    r.record("off", offCounts.map { f.string(fromByteCount: $0) })
}
