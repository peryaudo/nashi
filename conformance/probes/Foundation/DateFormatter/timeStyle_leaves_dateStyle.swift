// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_timeStyle_leaves_dateStyle(_ r: Recorder) {
    let f = DateFormatter()
    f.dateStyle = .full
    f.timeStyle = .medium
    r.record("dateStyleIsFull", f.dateStyle == .full)
    r.record("timeStyleIsMedium", f.timeStyle == .medium)
}
