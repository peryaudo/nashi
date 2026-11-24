// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dateIntervalOfWeekend(_ r: Recorder) {
    let function: (Calendar) -> (Date) -> DateInterval? = Calendar.dateIntervalOfWeekend(containing:)
    _ = function
    r.record("compiled", true)
}
