// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_equality_after_setting_change(_ r: Recorder) {
    let a = DateComponentsFormatter()
    let b = DateComponentsFormatter()
    a.unitsStyle = .full
    b.unitsStyle = .full
    r.record("equal", a == b)
    b.unitsStyle = .brief
    r.record("equalAfterChange", a == b)
}
