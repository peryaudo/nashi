// SPDX-License-Identifier: Apache-2.0
// Fraction digits in memory style.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_digits_memory(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.zeroPadsFractionDigits = true
    let adaptiveCounts: [Int64] = [3072, 5_242_880, 3_221_225_472]
    r.record("adaptive", adaptiveCounts.map { f.string(fromByteCount: $0) })
    f.isAdaptive = false
    let fixedCounts: [Int64] = [3072, 5_242_880, 3_221_225_472]
    r.record("fixed", fixedCounts.map { f.string(fromByteCount: $0) })
}
