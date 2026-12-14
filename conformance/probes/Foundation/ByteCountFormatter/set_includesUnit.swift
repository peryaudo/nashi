// SPDX-License-Identifier: Apache-2.0
// includesUnit reads back what was written, both values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_includesUnit(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.includesUnit = false
    r.record("afterFalse", f.includesUnit)
    f.includesUnit = true
    r.record("afterTrue", f.includesUnit)
    f.includesUnit = false
    r.record("afterSecondFalse", f.includesUnit)
}
