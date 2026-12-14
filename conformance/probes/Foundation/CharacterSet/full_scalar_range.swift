// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_CharacterSet_full_scalar_range(_ r: Recorder) {
    let set = CharacterSet(charactersIn: "\u{0}"..."\u{10FFFF}")
    let count = (0...0x10FFFF).reduce(into: 0) { count, point in
        if let scalar = Unicode.Scalar(point), set.contains(scalar) { count += 1 }
    }
    r.record("count", count)
    r.record("inverseEmpty", set.inverted.isEmpty)
}
