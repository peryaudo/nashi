// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_isDate_equalTo(_ r: Recorder) {
    let function: (Calendar) -> (Date, Date, Calendar.Component) -> Bool = Calendar.isDate(_:equalTo:toGranularity:)
    _ = function
    r.record("compiled", true)
}
