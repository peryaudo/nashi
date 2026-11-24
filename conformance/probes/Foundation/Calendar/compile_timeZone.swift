// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_timeZone(_ r: Recorder) {
    let path: WritableKeyPath<Calendar, TimeZone> = \Calendar.timeZone
    _ = path
    r.record("compiled", true)
}
