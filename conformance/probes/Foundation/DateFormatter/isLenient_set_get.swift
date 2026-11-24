// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_isLenient_set_get(_ r: Recorder) {
    let f = DateFormatter()
    f.isLenient = true
    let on = f.isLenient
    f.isLenient = false
    r.record("afterTrue", on)
    r.record("afterFalse", f.isLenient)
}
