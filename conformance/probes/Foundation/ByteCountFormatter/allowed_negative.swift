// SPDX-License-Identifier: Apache-2.0
// Negative counts with a single allowed unit.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_allowed_negative(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useBytes
    let bytesCounts: [Int64] = [-1, -1_234_567]
    r.record("bytes", bytesCounts.map { f.string(fromByteCount: $0) })
    f.allowedUnits = .useKB
    let kbCounts: [Int64] = [-1, -1_234_567]
    r.record("kb", kbCounts.map { f.string(fromByteCount: $0) })
}
