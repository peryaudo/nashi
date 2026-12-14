// SPDX-License-Identifier: Apache-2.0
// allowedUnits = [.useKB, .useMB] across sizes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_allowed_kb_mb(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = [.useKB, .useMB]
    let decimalCounts: [Int64] = [0, 4, 4_200, 999_999, 1_000_001, 7_700_000_000]
    r.record("decimal", decimalCounts.map { f.string(fromByteCount: $0) })
    f.countStyle = .binary
    let binaryCounts: [Int64] = [4, 4_200, 1_048_576, 7_700_000_000]
    r.record("binary", binaryCounts.map { f.string(fromByteCount: $0) })
}
