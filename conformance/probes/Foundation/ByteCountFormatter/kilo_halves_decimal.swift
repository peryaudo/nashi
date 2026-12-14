// SPDX-License-Identifier: Apache-2.0
// U6: rounding of kilobyte values at halves, decimal.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_kilo_halves_decimal(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let textCounts: [Int64] = [1499, 1500, 2500, 3500, 1_499_999, 10_500, 999_999]
    r.record("text", textCounts.map { f.string(fromByteCount: $0) })
}
