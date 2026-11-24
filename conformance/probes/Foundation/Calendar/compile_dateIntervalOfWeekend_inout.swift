// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dateIntervalOfWeekend_inout(_ r: Recorder) {
    let function: (Calendar) -> (Date, inout Date, inout TimeInterval) -> Bool = Calendar.dateIntervalOfWeekend(containing:start:interval:)
    _ = function
    r.record("compiled", true)
}
