// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_minimumDaysInFirstWeek(_ r: Recorder) {
    let path: WritableKeyPath<Calendar, Int> = \Calendar.minimumDaysInFirstWeek
    _ = path
    r.record("compiled", true)
}
