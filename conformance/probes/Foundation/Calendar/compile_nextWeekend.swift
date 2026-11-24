// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_nextWeekend(_ r: Recorder) {
    let function: (Calendar) -> (Date, Calendar.SearchDirection) -> DateInterval? = Calendar.nextWeekend(startingAfter:direction:)
    _ = function
    r.record("compiled", true)
}
