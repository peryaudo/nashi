// SPDX-License-Identifier: Apache-2.0
// U9: zero with allowsNonnumericFormatting false, file style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_zero_nonnumeric_off_file(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .file
    f.allowsNonnumericFormatting = false
    let textCounts: [Int64] = [0, 1]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
