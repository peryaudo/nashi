// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_type_NumberingSystem(_ r: Recorder) {
    let t0: Locale.NumberingSystem.Type = Locale.NumberingSystem.self; _ = t0
    r.record("compiled", true)
}
