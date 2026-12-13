// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_DateComponents_calendar(_ r: Recorder) {
    let path: KeyPath<DateComponents, Calendar?> = \DateComponents.calendar
    r.record("writable", (path as PartialKeyPath<DateComponents>) is WritableKeyPath<DateComponents, Calendar?>)
}
