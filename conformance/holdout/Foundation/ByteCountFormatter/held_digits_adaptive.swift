// SPDX-License-Identifier: Apache-2.0
// Fraction digits, adaptive, with and without padding.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_digits_adaptive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let plainCounts: [Int64] = [4_040_000, 72_000_000, 3_100_000_000, 6_000_000_000_000]
    r.record("plain", plainCounts.map { f.string(fromByteCount: $0) })
    f.zeroPadsFractionDigits = true
    let paddedCounts: [Int64] = [4_040_000, 72_000_000, 3_100_000_000, 6_000_000_000_000]
    r.record("padded", paddedCounts.map { f.string(fromByteCount: $0) })
}
