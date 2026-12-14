// SPDX-License-Identifier: Apache-2.0
// Where binary KB half steps stop rounding, negative counts.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_binary_limit_kb_halves_negative(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    let exponents: [Int] = [30, 40, 43, 46, 49, 51]
    for e in exponents {
        let even: Int64 = (Int64(1) << e) * 1024
        let odd: Int64 = even + 1024
        let steps: [Int64] = [511, 512, 513, 1023]
        let counts: [Int64] = steps.map { even + $0 } + steps.map { odd + $0 }
        r.record("kb\(e)", counts.map { f.string(fromByteCount: -$0) })
    }
}
