// SPDX-License-Identifier: Apache-2.0
// A copy's settings do not follow later changes of the original.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_copy_is_independent(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.countStyle = .decimal
    let copy = f.copy() as? ByteCountFormatter
    f.countStyle = .binary
    f.includesUnit = false
    r.record("copyStyle", copy?.countStyle.rawValue)
    r.record("copyUnit", copy?.includesUnit)
    r.record("copyText", copy?.string(fromByteCount: 1024))
    r.record("originalText", f.string(fromByteCount: 1024))
}
