// SPDX-License-Identifier: Apache-2.0
// U8: Int64.min, which has no positive counterpart.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_int64_min(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [Int64.min]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
