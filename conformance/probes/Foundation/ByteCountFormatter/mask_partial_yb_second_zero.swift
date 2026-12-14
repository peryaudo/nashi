// SPDX-License-Identifier: Apache-2.0
// A mask holding only bit 9, one of the useYBOrHigher bits, formatting zero.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_mask_partial_yb_second_zero(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = ByteCountFormatter.Units(rawValue: 1 << 9)
    r.record("words", f.string(fromByteCount: 0))
    f.allowsNonnumericFormatting = false
    r.record("numeric", f.string(fromByteCount: 0))
}
