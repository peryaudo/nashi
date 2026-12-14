// SPDX-License-Identifier: Apache-2.0
// zeroPadsFractionDigits reads back what was written, both values.
import Foundation
import ProbeKit

func probe_Foundation_ByteCountFormatter_set_zeroPadsFractionDigits(_ r: Recorder) {
    let f = ByteCountFormatter()
    f.zeroPadsFractionDigits = false
    r.record("afterFalse", f.zeroPadsFractionDigits)
    f.zeroPadsFractionDigits = true
    r.record("afterTrue", f.zeroPadsFractionDigits)
    f.zeroPadsFractionDigits = false
    r.record("afterSecondFalse", f.zeroPadsFractionDigits)
}
