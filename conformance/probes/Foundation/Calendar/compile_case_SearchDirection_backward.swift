// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_case_SearchDirection_backward(_ r: Recorder) {
    let value: Calendar.SearchDirection = .backward
    _ = value
    r.record("compiled", true)
}
