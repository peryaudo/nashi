// SPDX-License-Identifier: Apache-2.0
// Nonadaptive, unpadded digits of counts below one KB when only KB is allowed.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_nonadaptive_below_kb_unpadded(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    f.allowedUnits = .useKB
    f.isAdaptive = false
    f.zeroPadsFractionDigits = false
    let counts: [Int64] = [1, 5, 12, 123, 500, 999, -123]
    r.record("strings", counts.map { f.string(fromByteCount: $0) })
}
