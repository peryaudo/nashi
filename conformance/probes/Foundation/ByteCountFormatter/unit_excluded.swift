// SPDX-License-Identifier: Apache-2.0
// U17: includesUnit false leaves the number.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_unit_excluded(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesUnit = false
    let textCounts: [Int64] = [1, 2, 1500, 1_234_567_890, -5000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
