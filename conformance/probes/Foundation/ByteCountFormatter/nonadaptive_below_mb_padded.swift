// SPDX-License-Identifier: Apache-2.0
// Nonadaptive, padded digits of counts below one MB when only MB is allowed.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_nonadaptive_below_mb_padded(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useMB
    f.isAdaptive = false
    f.zeroPadsFractionDigits = true
    let counts: [Int64] = [1, 123, 1234, 12_345, 123_456, 999_999]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
