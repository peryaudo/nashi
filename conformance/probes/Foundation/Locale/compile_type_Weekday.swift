// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_type_Weekday(_ r: Recorder) {
    let t0: Locale.Weekday.Type = Locale.Weekday.self; _ = t0
    r.record("compiled", true)
}
