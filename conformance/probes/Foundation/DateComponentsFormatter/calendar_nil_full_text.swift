// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_calendar_nil_full_text(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.calendar = nil
    f.unitsStyle = .full
    f.allowedUnits = [.hour, .minute]
    r.record("text", f.string(from: TimeInterval(3725)))
}
