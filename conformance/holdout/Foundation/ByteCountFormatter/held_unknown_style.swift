// SPDX-License-Identifier: Apache-2.0
// Formatting with another count style that no case names.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_unknown_style(_ r: Recorder) {
    guard let style = ByteCountFormatter.CountStyle(rawValue: 17) else {
        r.record("made", false)
        return
    }
    let f = ByteCountFormatter()
    f.countStyle = style
    let counts: [Int64] = [1001, 1020, 999_999, 1_500_000, 5_000_000_000]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
