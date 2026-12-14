// SPDX-License-Identifier: Apache-2.0
// The class method with other counts in every style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_class_method_values(_ r: Recorder) {
    let styles: [ByteCountFormatter.CountStyle] = [.binary, .decimal, .memory, .file]
    let counts: [Int64] = [7, -512, 4096, 33_000_000, 2_200_000_000_000]
    r.record("text", styles.map { style in counts.map { ByteCountFormatter.string(fromByteCount: $0, countStyle: style) } })
}
