// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_isDateInWeekend(_ r: Recorder) {
    let function: (Calendar) -> (Date) -> Bool = Calendar.isDateInWeekend(_:)
    _ = function
    r.record("compiled", true)
}
