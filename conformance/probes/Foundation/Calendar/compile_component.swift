// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_component(_ r: Recorder) {
    let function: (Calendar) -> (Calendar.Component, Date) -> Int = Calendar.component(_:from:)
    _ = function
    r.record("compiled", true)
}
