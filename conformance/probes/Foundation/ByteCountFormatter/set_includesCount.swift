// SPDX-License-Identifier: Apache-2.0
// includesCount reads back what was written, both values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_includesCount(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.includesCount = false
    r.record("afterFalse", f.includesCount)
    f.includesCount = true
    r.record("afterTrue", f.includesCount)
    f.includesCount = false
    r.record("afterSecondFalse", f.includesCount)
}
