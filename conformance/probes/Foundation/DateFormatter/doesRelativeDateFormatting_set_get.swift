// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_doesRelativeDateFormatting_set_get(_ r: Recorder) {
    let f = DateFormatter()
    f.doesRelativeDateFormatting = true
    let on = f.doesRelativeDateFormatting
    f.doesRelativeDateFormatting = false
    r.record("afterTrue", on)
    r.record("afterFalse", f.doesRelativeDateFormatting)
}
