// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_case_Identifier_ethiopicAmeteMihret(_ r: Recorder) {
    let value: Calendar.Identifier = .ethiopicAmeteMihret
    _ = value
    r.record("compiled", true)
}
