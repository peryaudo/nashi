// SPDX-License-Identifier: Apache-2.0
// Memory-style KB rounding near both signed limits.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_binary_limit_memory(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.allowedUnits = .useKB
    let upper: [Int64] = [3072, 2560, 768, 514, 510, 1]
    r.record("upper", upper.map { f.string(fromByteCount: Int64.max - $0) })
    let lower: [Int64] = [2, 510, 514, 768, 2560]
    r.record("lower", lower.map { f.string(fromByteCount: Int64.min + $0) })
}
