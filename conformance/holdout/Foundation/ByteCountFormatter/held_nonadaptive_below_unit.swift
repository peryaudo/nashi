// SPDX-License-Identifier: Apache-2.0
// Nonadaptive digits of other counts below one permitted unit.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_nonadaptive_below_unit(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useKB
    f.isAdaptive = false
    f.zeroPadsFractionDigits = true
    let counts: [Int64] = [3, 7, 77, 777, 1020, -7]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
