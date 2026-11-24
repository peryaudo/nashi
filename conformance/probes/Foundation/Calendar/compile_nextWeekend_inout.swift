// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_nextWeekend_inout(_ r: Recorder) {
    let function: (Calendar) -> (Date, inout Date, inout TimeInterval, Calendar.SearchDirection) -> Bool = Calendar.nextWeekend(startingAfter:start:interval:direction:)
    _ = function
    r.record("compiled", true)
}
