// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponentsFormatter_defaults_calendar(_ r: Recorder) {
    let f = DateComponentsFormatter()
    r.record("isNil", f.calendar == nil)
    r.record("isAutoupdatingCurrent", f.calendar == Calendar.autoupdatingCurrent)
    r.record("localeIsCurrent", f.calendar?.locale?.identifier == Locale.current.identifier)
}
