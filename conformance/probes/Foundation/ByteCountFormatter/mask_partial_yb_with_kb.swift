// SPDX-License-Identifier: Apache-2.0
// useKB together with one of the useYBOrHigher bits.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_mask_partial_yb_with_kb(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = [.useKB, ByteCountFormatter.Units(rawValue: 1 << 9)]
    let counts: [Int64] = [1, 1500, 1_500_000, 1_000_000_000_000, Int64.max]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
