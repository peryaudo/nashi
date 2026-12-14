// SPDX-License-Identifier: Apache-2.0
// U14: isAdaptive false, zeroPadsFractionDigits false, decimal.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_adaptive_false_pad_false_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.isAdaptive = false
    f.zeroPadsFractionDigits = false
    let textCounts: [Int64] = [999_000, 1_234_567, 1_500_000, 12_345_678, 123_456_789, 1_190_000_000, 1_200_000_000, 1000, 1500, 1_000_000_000_000]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
