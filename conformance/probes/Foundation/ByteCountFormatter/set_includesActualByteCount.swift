// SPDX-License-Identifier: Apache-2.0
// includesActualByteCount reads back what was written, both values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_includesActualByteCount(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.includesActualByteCount = false
    r.record("afterFalse", f.includesActualByteCount)
    f.includesActualByteCount = true
    r.record("afterTrue", f.includesActualByteCount)
    f.includesActualByteCount = false
    r.record("afterSecondFalse", f.includesActualByteCount)
}
