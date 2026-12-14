// SPDX-License-Identifier: Apache-2.0
// U19: includesActualByteCount when only bytes are allowed.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_actual_bytes_allowed_bytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesActualByteCount = true
    f.allowedUnits = .useBytes
    let textCounts: [Int64] = [0, 1, 999, 1000, 1500, 722_842, 1_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
