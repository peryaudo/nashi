// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_type_MatchingPolicy(_ r: Recorder) {
    let type: Calendar.MatchingPolicy.Type = Calendar.MatchingPolicy.self
    _ = type
    r.record("compiled", true)
}
