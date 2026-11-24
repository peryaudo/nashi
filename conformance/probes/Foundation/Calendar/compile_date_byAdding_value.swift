// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_date_byAdding_value(_ r: Recorder) {
    let function: (Calendar) -> (Calendar.Component, Int, Date, Bool) -> Date? = Calendar.date(byAdding:value:to:wrappingComponents:)
    _ = function
    r.record("compiled", true)
}
