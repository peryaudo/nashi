// SPDX-License-Identifier: Apache-2.0
// U8: Int64.min + 1.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_int64_min_plus_one(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    let textCounts: [Int64] = [Int64.min + 1]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
