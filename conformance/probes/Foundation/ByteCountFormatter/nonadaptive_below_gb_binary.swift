// SPDX-License-Identifier: Apache-2.0
// Nonadaptive binary digits below one GB when GB is the smallest allowed unit.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_nonadaptive_below_gb_binary(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = [.useGB, .useTB]
    f.isAdaptive = false
    f.zeroPadsFractionDigits = true
    let counts: [Int64] = [1, 1_234_567, 12_345_678, 123_456_789]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
