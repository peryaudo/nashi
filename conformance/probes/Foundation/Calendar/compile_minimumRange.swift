// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_minimumRange(_ r: Recorder) {
    let function: (Calendar) -> (Calendar.Component) -> Range<Int>? = Calendar.minimumRange(of:)
    _ = function
    r.record("compiled", true)
}
