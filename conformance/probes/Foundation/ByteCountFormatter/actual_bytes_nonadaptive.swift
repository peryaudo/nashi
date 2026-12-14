// SPDX-License-Identifier: Apache-2.0
// includesActualByteCount with isAdaptive false and padding on.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_actual_bytes_nonadaptive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesActualByteCount = true
    f.isAdaptive = false
    f.zeroPadsFractionDigits = true
    let textCounts: [Int64] = [1500, 2_000_000, -3_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
