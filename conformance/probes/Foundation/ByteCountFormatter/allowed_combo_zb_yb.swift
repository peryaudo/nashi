// SPDX-License-Identifier: Apache-2.0
// U11: allowedUnits = [.useZB, .useYBOrHigher], values between and below the units.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_allowed_combo_zb_yb(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = [.useZB, .useYBOrHigher]
    let decimalCounts: [Int64] = [0, 1, 999, 1000, 999_999, 1_000_000, 500_000_000, 999_999_999, 1_000_000_000, 2_000_000_000_000, Int64.max]
    r.record("decimal", decimalCounts.map { f.string(fromByteCount: $0) })
    f.countStyle = .binary
    let binaryCounts: [Int64] = [1, 1023, 1024, 1_048_576, 1_073_741_824, 1_099_511_627_776]
    r.record("binary", binaryCounts.map { f.string(fromByteCount: $0) })
}
