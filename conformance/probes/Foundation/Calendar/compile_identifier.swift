// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_identifier(_ r: Recorder) {
    let path: KeyPath<Calendar, Calendar.Identifier> = \Calendar.identifier
    r.record("writable", (path as PartialKeyPath<Calendar>) is WritableKeyPath<Calendar, Calendar.Identifier>)
}
