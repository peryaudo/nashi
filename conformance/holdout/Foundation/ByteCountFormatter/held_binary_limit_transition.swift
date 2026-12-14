// SPDX-License-Identifier: Apache-2.0
// Memory-style KB on both sides of 2^61 bytes, both signs.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_binary_limit_transition(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.allowedUnits = .useKB
    let base: Int64 = Int64(1) << 61
    let offsets: [Int64] = [-2560, -514, -510, -2, 0, 2, 510, 514]
    r.record("plus", offsets.map { f.string(fromByteCount: base + $0) })
    r.record("minus", offsets.map { f.string(fromByteCount: -(base + $0)) })
}
