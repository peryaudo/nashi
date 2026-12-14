// SPDX-License-Identifier: Apache-2.0
// U19: includesActualByteCount, binary.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_actual_bytes_binary(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.includesActualByteCount = true
    let textCounts: [Int64] = [1, 1023, 1024, 1536, 1_048_576, -1536, -1]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
