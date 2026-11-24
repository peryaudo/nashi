// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_date_byAdding_components(_ r: Recorder) {
    let function: (Calendar) -> (DateComponents, Date, Bool) -> Date? = Calendar.date(byAdding:to:wrappingComponents:)
    _ = function
    r.record("compiled", true)
}
