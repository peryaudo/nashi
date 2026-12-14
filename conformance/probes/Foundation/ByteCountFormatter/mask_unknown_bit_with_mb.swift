// SPDX-License-Identifier: Apache-2.0
// useMB together with bit 20, which no constant names.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_mask_unknown_bit_with_mb(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = [.useMB, ByteCountFormatter.Units(rawValue: 1 << 20)]
    let counts: [Int64] = [1, 1500, 1_500_000, 1_000_000_000_000, Int64.max]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
