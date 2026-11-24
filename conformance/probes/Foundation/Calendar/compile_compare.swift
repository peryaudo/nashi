// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_compare(_ r: Recorder) {
    let function: (Calendar) -> (Date, Date, Calendar.Component) -> ComparisonResult = Calendar.compare(_:to:toGranularity:)
    _ = function
    r.record("compiled", true)
}
