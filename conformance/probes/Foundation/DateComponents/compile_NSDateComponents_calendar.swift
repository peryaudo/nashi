// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSDateComponents_calendar(_ r: Recorder) {
    let path: KeyPath<NSDateComponents, Calendar?> = \NSDateComponents.calendar
    r.record("writable", (path as PartialKeyPath<NSDateComponents>) is ReferenceWritableKeyPath<NSDateComponents, Calendar?>)
}
