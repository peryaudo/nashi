// SPDX-License-Identifier: Apache-2.0
// The class method with the count style of raw value 4.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_unknown_style_class_method(_ r: Recorder) {
    guard let style = ByteCountFormatter.CountStyle(rawValue: 4) else {
        r.record("made", false)
        return
    }
    let counts: [Int64] = [1023, 1_000_000, 1_000_000_000_000]
    r.record("strings", counts.map { ByteCountFormatter.string(fromByteCount: $0, countStyle: style) })
}
