// SPDX-License-Identifier: Apache-2.0
// Formatting with the count style of raw value Int.max, which no case names.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_unknown_style_max(_ r: Recorder) {
    guard let style = ByteCountFormatter.CountStyle(rawValue: Int.max) else {
        r.record("made", false)
        return
    }
    let f = ByteCountFormatter()
    f.countStyle = style
    r.record("readBack", f.countStyle.rawValue)
    let counts: [Int64] = [0, 1000, 1023, 1024, 1500, 1_000_000, 1_048_576, -1_500_000_000]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
