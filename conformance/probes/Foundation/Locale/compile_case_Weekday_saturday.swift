// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_case_Weekday_saturday(_ r: Recorder) {
    let c0: Locale.Weekday = .saturday; _ = c0
    r.record("compiled", true)
}
