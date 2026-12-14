// SPDX-License-Identifier: Apache-2.0
// Another count style with bits above the low 32.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_style_upper_bits(_ r: Recorder) {
    let raws: [Int] = [(7 << 32) + 3]
    let counts: [Int64] = [1001, 1020, 999_999, 5_000_000_000]
    for (index, raw) in raws.enumerated() {
        guard let style = ByteCountFormatter.CountStyle(rawValue: raw) else {
            r.record("made\(index)", false)
            continue
        }
        let f = ByteCountFormatter()
        f.countStyle = style
        r.record("styleRaw\(index)", style.rawValue)
        r.record("readBack\(index)", f.countStyle.rawValue)
        r.record("strings\(index)", counts.map { f.string(fromByteCount: $0) })
        r.record("classMethod\(index)", counts.map { ByteCountFormatter.string(fromByteCount: $0, countStyle: style) })
    }
}
