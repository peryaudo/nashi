// SPDX-License-Identifier: Apache-2.0
// A copy formats as its original does.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_copy_formats_alike(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .binary
    f.allowedUnits = .useMB
    f.includesActualByteCount = true
    f.isAdaptive = false
    let copy = f.copy() as? ByteCountFormatter
    r.record("copy", copy?.string(fromByteCount: 5_000_000))
    r.record("original", f.string(fromByteCount: 5_000_000))
}
