// SPDX-License-Identifier: Apache-2.0
// Parts with isAdaptive off and padding on.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_parts_excluded_adaptive_off(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.isAdaptive = false
    f.zeroPadsFractionDigits = true
    f.includesUnit = false
    let numberCounts: [Int64] = [1_500_000, 2_000_000_000]
    r.record("number", numberCounts.map { f.string(fromByteCount: $0) })
    f.includesUnit = true
    f.includesCount = false
    let unitCounts: [Int64] = [1_500_000, 2_000_000_000]
    r.record("unit", unitCounts.map { f.string(fromByteCount: $0) })
}
