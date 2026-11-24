// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateFormatter_dateStyle_leaves_timeStyle(_ r: Recorder) {
    let f = DateFormatter()
    f.timeStyle = .long
    f.dateStyle = .short
    r.record("timeStyleIsLong", f.timeStyle == .long)
    r.record("dateStyleIsShort", f.dateStyle == .short)
}
