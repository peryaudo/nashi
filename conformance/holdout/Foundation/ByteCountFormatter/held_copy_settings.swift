// SPDX-License-Identifier: Apache-2.0
// A copy made after other changes formats like the original.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_held_copy_settings(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .memory
    f.allowedUnits = .useKB
    f.includesActualByteCount = true
    f.zeroPadsFractionDigits = true
    let copy = f.copy() as? ByteCountFormatter
    r.record("copy", copy?.string(fromByteCount: 3_000_000))
    r.record("original", f.string(fromByteCount: 3_000_000))
    r.record("units", copy?.allowedUnits.rawValue)
}
