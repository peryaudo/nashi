// SPDX-License-Identifier: Apache-2.0
// countStyle reads back each style written.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_countStyle(_ r: Recorder) {
    let f = ByteCountFormatter()
    var read: [Int] = []
    for style: ByteCountFormatter.CountStyle in [.binary, .decimal, .memory, .file] {
        f.countStyle = style
        read.append(f.countStyle.rawValue)
    }
    r.record("read", read)
}
