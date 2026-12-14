// SPDX-License-Identifier: Apache-2.0
// useMB together with bit 20, which no constant names, formatting zero.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_mask_unknown_bit_with_mb_zero(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = [.useMB, ByteCountFormatter.Units(rawValue: 1 << 20)]
    r.record("words", f.string(fromByteCount: 0))
    f.allowsNonnumericFormatting = false
    r.record("numeric", f.string(fromByteCount: 0))
}
