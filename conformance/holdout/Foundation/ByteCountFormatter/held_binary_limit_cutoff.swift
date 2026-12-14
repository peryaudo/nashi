// SPDX-License-Identifier: Apache-2.0
// Memory-style KB on both sides of 10^15 KB, both signs.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_binary_limit_cutoff(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.allowedUnits = .useKB
    let base: Int64 = 1_000_000_000_000_000 * 1024
    let offsets: [Int64] = [-204_800, -2304, -1792, -768, -300, -2, 2, 300, 700, 1792, 204_800]
    r.record("plus", offsets.map { f.string(fromByteCount: base + $0) })
    r.record("minus", offsets.map { f.string(fromByteCount: -(base + $0)) })
}
