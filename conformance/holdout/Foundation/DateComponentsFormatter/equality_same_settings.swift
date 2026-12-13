// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_equality_same_settings(_ r: Recorder) {
    let a = DateComponentsFormatter()
    let b = DateComponentsFormatter()
    a.unitsStyle = .short
    b.unitsStyle = .short
    r.record("equal", a == b)
    b.unitsStyle = .full
    r.record("equalAfterChange", a == b)
}
