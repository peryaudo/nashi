// SPDX-License-Identifier: Apache-2.0
// U16: the unit word alone for single and many bytes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_count_excluded_allowed_bytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.includesCount = false
    f.allowedUnits = .useBytes
    let textCounts: [Int64] = [1, 2, -1, 5_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
