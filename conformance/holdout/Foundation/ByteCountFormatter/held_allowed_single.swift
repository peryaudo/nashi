// SPDX-License-Identifier: Apache-2.0
// Single units TB, PB and MB at other sizes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_allowed_single(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useTB
    let tbCounts: [Int64] = [5_000_000_000, 7_654_000_000_000]
    r.record("tb", tbCounts.map { f.string(fromByteCount: $0) })
    f.allowedUnits = .usePB
    let pbCounts: [Int64] = [7_654_000_000_000, 2_500_000_000_000_000]
    r.record("pb", pbCounts.map { f.string(fromByteCount: $0) })
    f.allowedUnits = .useMB
    let mbCounts: [Int64] = [4_321, 87_654_321, 87_654_321_000]
    r.record("mb", mbCounts.map { f.string(fromByteCount: $0) })
}
