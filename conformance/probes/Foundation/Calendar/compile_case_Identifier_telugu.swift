// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_case_Identifier_telugu(_ r: Recorder) {
    let value: Calendar.Identifier = .telugu
    _ = value
    r.record("compiled", true)
}
