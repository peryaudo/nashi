// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_range(_ r: Recorder) {
    let function: (Calendar) -> (Calendar.Component, Calendar.Component, Date) -> Range<Int>? = Calendar.range(of:in:for:)
    _ = function
    r.record("compiled", true)
}
