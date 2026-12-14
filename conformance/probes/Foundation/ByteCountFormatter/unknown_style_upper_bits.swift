// SPDX-License-Identifier: Apache-2.0
// Count styles of raw value 1 and 2^32 + 1, equal in their low 32 bits.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_unknown_style_upper_bits(_ r: Recorder) {
    let raws: [Int] = [1, (1 << 32) + 1]
    let counts: [Int64] = [1000, 1023, 1024, 1500, 1_000_000, 1_048_576, -1_500_000_000]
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
