// SPDX-License-Identifier: Apache-2.0
// Binary KB half steps of both signs at other magnitudes.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_binary_limit_halves(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    let exponents: [Int] = [36, 42, 47, 50, 52]
    for e in exponents {
        let base: Int64 = (Int64(1) << e) * 1024 + 3 * 1024
        let steps: [Int64] = [510, 512, 514, 768]
        let counts: [Int64] = steps.map { base + $0 }
        r.record("plus\(e)", counts.map { f.string(fromByteCount: $0) })
        r.record("minus\(e)", counts.map { f.string(fromByteCount: -$0) })
    }
}
