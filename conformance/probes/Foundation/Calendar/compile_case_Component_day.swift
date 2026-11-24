// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_case_Component_day(_ r: Recorder) {
    let value: Calendar.Component = .day
    _ = value
    r.record("compiled", true)
}
