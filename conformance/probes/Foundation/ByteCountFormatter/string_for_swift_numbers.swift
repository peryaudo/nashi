// SPDX-License-Identifier: Apache-2.0
// U28: string(for:) of a Swift Int and Double.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_string_for_swift_numbers(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let integer: Int = 2048
    let double: Double = 2048.0
    r.record("int", f.string(for: integer))
    r.record("double", f.string(for: double))
}
