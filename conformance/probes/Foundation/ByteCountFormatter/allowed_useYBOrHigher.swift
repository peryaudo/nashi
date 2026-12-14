// SPDX-License-Identifier: Apache-2.0
// U10: allowedUnits = .useYBOrHigher alone, decimal and binary.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_allowed_useYBOrHigher(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useYBOrHigher
    let decimalCounts: [Int64] = [0, 1, 1023, 1024, 1_500_000, 1_000_000_000, 1_099_511_627_776, Int64.max]
    r.record("decimal", decimalCounts.map { f.string(fromByteCount: $0) })
    f.countStyle = .binary
    let binaryCounts: [Int64] = [0, 1, 1023, 1024, 1_500_000, 1_000_000_000, 1_099_511_627_776, Int64.max]
    r.record("binary", binaryCounts.map { f.string(fromByteCount: $0) })
}
