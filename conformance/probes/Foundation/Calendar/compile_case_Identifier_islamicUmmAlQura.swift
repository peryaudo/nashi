// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Calendar_compile_case_Identifier_islamicUmmAlQura(_ r: Recorder) {
    let value: Calendar.Identifier = .islamicUmmAlQura
    _ = value
    r.record("compiled", true)
}
