// SPDX-License-Identifier: Apache-2.0
// U21: the zero text and the parenthetical.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_actual_bytes_zero_nonnumeric(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesActualByteCount = true
    f.allowsNonnumericFormatting = true
    let onCounts: [Int64] = [0]
    r.record("on", onCounts.map { f.string(fromByteCount: $0) })
    f.allowsNonnumericFormatting = false
    let offCounts: [Int64] = [0]
    r.record("off", offCounts.map { f.string(fromByteCount: $0) })
}
