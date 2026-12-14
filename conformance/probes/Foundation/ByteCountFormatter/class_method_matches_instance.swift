// SPDX-License-Identifier: Apache-2.0
// The class method uses the default settings of an instance.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_class_method_matches_instance(_ r: Recorder) {
    let counts: [Int64] = [0, 1, 1023, 1_234_567, 9_876_543_210]
    let styles: [ByteCountFormatter.CountStyle] = [.file, .memory, .decimal, .binary]
    var same: [Bool] = []
    for style in styles {
        let f = ByteCountFormatter()
        f.countStyle = style
        for count in counts {
            same.append(f.string(fromByteCount: count) == ByteCountFormatter.string(fromByteCount: count, countStyle: style))
        }
    }
    r.record("same", same)
}
