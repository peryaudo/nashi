// SPDX-License-Identifier: Apache-2.0
// Bytes only, at other sizes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_allowed_bytes_large(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.allowedUnits = .useBytes
    let textCounts: [Int64] = [2, -4096, 98_765_432_109]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
