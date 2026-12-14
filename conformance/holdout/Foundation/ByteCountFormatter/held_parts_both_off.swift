// SPDX-License-Identifier: Apache-2.0
// Both parts off with other counts and settings.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_parts_both_off(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.includesCount = false
    f.includesUnit = false
    f.includesActualByteCount = true
    let textCounts: [Int64] = [0, -5, 7_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
