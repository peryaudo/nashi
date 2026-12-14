// SPDX-License-Identifier: Apache-2.0
// isAdaptive reads back what was written, both values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_isAdaptive(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.isAdaptive = false
    r.record("afterFalse", f.isAdaptive)
    f.isAdaptive = true
    r.record("afterTrue", f.isAdaptive)
    f.isAdaptive = false
    r.record("afterSecondFalse", f.isAdaptive)
}
