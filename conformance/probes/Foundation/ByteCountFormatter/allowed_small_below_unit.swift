// SPDX-License-Identifier: Apache-2.0
// U11: values far below the only allowed unit.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_allowed_small_below_unit(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useGB
    let textCounts: [Int64] = [1, 1000, 999_999, 1_000_000, 4_999_999, 5_000_000, 10_000_000, -1]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
