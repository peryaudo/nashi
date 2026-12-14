// SPDX-License-Identifier: Apache-2.0
// Fraction digits, not adaptive, with and without padding.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_digits_nonadaptive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .file
    f.isAdaptive = false
    let plainCounts: [Int64] = [2_000, 45_000, 8_070_000, 3_100_000_000]
    r.record("plain", plainCounts.map { f.string(fromByteCount: $0) })
    f.zeroPadsFractionDigits = true
    let paddedCounts: [Int64] = [2_000, 45_000, 8_070_000, 3_100_000_000]
    r.record("padded", paddedCounts.map { f.string(fromByteCount: $0) })
}
