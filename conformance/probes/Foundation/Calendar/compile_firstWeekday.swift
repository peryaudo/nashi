// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_firstWeekday(_ r: Recorder) {
    let path: WritableKeyPath<Calendar, Int> = \Calendar.firstWeekday
    _ = path
    r.record("compiled", true)
}
