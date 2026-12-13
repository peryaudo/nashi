// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_DateComponents_compile_NSCalendar_calendarIdentifier(_ r: Recorder) {
    let f: (NSCalendar) -> NSCalendar.Identifier = { $0.calendarIdentifier }; _ = f
    r.record("compiled", true)
}
