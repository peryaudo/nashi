// SPDX-License-Identifier: Apache-2.0
// Turning allowsNonnumericFormatting off leaves non-zero counts.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_nonnumeric_off_other_values(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowsNonnumericFormatting = false
    let textCounts: [Int64] = [1, -1, 1000, 1_500_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
