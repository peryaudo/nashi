// SPDX-License-Identifier: Apache-2.0
// U8: negative counts, binary.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_negative_counts_binary(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    let textCounts: [Int64] = [-2, -1023, -1024, -1536, -1_048_576, -1_099_511_627_776]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
