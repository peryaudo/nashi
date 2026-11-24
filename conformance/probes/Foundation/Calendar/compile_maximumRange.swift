// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_maximumRange(_ r: Recorder) {
    let function: (Calendar) -> (Calendar.Component) -> Range<Int>? = Calendar.maximumRange(of:)
    _ = function
    r.record("compiled", true)
}
