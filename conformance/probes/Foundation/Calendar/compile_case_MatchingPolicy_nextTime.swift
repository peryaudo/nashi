// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_case_MatchingPolicy_nextTime(_ r: Recorder) {
    let value: Calendar.MatchingPolicy = .nextTime
    _ = value
    r.record("compiled", true)
}
