// SPDX-License-Identifier: Apache-2.0
// U9: zero with allowsNonnumericFormatting true, memory style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_zero_nonnumeric_on_memory(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.allowsNonnumericFormatting = true
    let textCounts: [Int64] = [0, 1]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
