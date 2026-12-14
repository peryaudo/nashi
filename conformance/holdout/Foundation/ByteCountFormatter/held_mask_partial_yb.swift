// SPDX-License-Identifier: Apache-2.0
// Another mask of one useYBOrHigher bit.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_mask_partial_yb(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = ByteCountFormatter.Units(rawValue: 1 << 12)
    let counts: [Int64] = [0, 2, 3072, 7_340_032, 5_000_000_000]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
