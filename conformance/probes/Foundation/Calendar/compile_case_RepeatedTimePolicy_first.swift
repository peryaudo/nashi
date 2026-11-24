// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_case_RepeatedTimePolicy_first(_ r: Recorder) {
    let value: Calendar.RepeatedTimePolicy = .first
    _ = value
    r.record("compiled", true)
}
