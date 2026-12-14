// SPDX-License-Identifier: Apache-2.0
// Where binary KB stops rounding, around 10^15 KB and by bisection from 2^49 to 2^50 KB.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_kb_cutoff_positive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    func format(_ q: Int64, _ rest: Int64) -> String {
        f.string(fromByteCount: (q * 1024 + rest))
    }
    let base: Int64 = 1_000_000_000_000_000
    let offsets: [Int64] = [-1280, -513, -512, -511, -256, -1, 0, 1, 511, 512, 513, 768]
    r.record("around", offsets.map { f.string(fromByteCount: (base * 1024 + $0)) })
    // Three quarters of a KB over q: rounding gives the next KB, a quotient does not.
    var low: Int64 = Int64(1) << 49
    var high: Int64 = (Int64(1) << 50) - 2
    while high - low > 1 {
        let q = low + (high - low) / 2
        let text = format(q, 768)
        if Int64(text.filter { $0.isNumber }) != q { low = q } else { high = q }
    }
    r.record("lastRounded", low)
    let near: [Int64] = [low - 1, low, high, high + 1]
    r.record("half", near.map { format($0, 512) })
    r.record("threeQuarters", near.map { format($0, 768) })
    r.record("oneShort", near.map { format($0, 1023) })
    let spread: [Int64] = [
        600_000_000_000_000, 800_000_000_000_000, 900_000_000_000_000,
        990_000_000_000_000, 999_999_999_999_999, 1_000_000_000_000_000,
        1_000_000_000_000_001, 1_010_000_000_000_000, 1_100_000_000_000_000,
    ]
    r.record("spread", spread.map { format($0, 768) })
}
