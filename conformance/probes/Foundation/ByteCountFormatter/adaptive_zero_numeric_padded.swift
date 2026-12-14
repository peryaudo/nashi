// SPDX-License-Identifier: Apache-2.0
// U14: numeric zero with adaptive precision and padding enabled.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_adaptive_zero_numeric_padded(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .file
    f.allowsNonnumericFormatting = false
    f.isAdaptive = true
    f.zeroPadsFractionDigits = true
    f.allowedUnits = .useMB
    r.record("megabytes", f.string(fromByteCount: 0))
}
