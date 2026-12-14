// SPDX-License-Identifier: Apache-2.0
// includesUnit false with grouped bytes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_unit_excluded_allowed_bytes(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesUnit = false
    f.allowedUnits = .useBytes
    let textCounts: [Int64] = [1, 1000, 1_234_567]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
