// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_dateInterval(_ r: Recorder) {
    let function: (Calendar) -> (Calendar.Component, Date) -> DateInterval? = Calendar.dateInterval(of:for:)
    _ = function
    r.record("compiled", true)
}
