// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dateInterval_inout(_ r: Recorder) {
    let function: (Calendar) -> (Calendar.Component, inout Date, inout TimeInterval, Date) -> Bool = Calendar.dateInterval(of:start:interval:for:)
    _ = function
    r.record("compiled", true)
}
