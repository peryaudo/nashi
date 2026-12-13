// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_calendar_set_nil_read_back(_ r: Recorder) {
    let f = DateComponentsFormatter()
    f.calendar = nil
    r.record("isNil", f.calendar == nil)
    r.record("identifier", f.calendar.map { "\($0.identifier)" })
    r.record("locale", f.calendar?.locale?.identifier)
}
