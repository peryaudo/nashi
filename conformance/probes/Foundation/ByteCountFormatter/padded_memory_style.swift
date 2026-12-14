// SPDX-License-Identifier: Apache-2.0
// Padding in memory style, adaptive and not.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_padded_memory_style(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.zeroPadsFractionDigits = true
    let adaptiveCounts: [Int64] = [1024, 1_048_576, 1_073_741_824]
    r.record("adaptive", adaptiveCounts.map { f.string(fromByteCount: $0) })
    f.isAdaptive = false
    let fixedCounts: [Int64] = [1024, 1_048_576, 1_073_741_824]
    r.record("fixed", fixedCounts.map { f.string(fromByteCount: $0) })
}
