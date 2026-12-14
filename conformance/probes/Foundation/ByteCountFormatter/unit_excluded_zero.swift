// SPDX-License-Identifier: Apache-2.0
// U17: includesUnit false at zero, nonnumeric on and off.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_unit_excluded_zero(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.includesUnit = false
    let onCounts: [Int64] = [0]
    r.record("on", onCounts.map { f.string(fromByteCount: $0) })
    f.allowsNonnumericFormatting = false
    let offCounts: [Int64] = [0]
    r.record("off", offCounts.map { f.string(fromByteCount: $0) })
}
