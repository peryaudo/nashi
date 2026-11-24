// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_veryShortStandaloneWeekdaySymbols(_ r: Recorder) {
    let path: KeyPath<Calendar, [String]> = \Calendar.veryShortStandaloneWeekdaySymbols
    r.record("writable", (path as PartialKeyPath<Calendar>) is WritableKeyPath<Calendar, [String]>)
}
