// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_type_Script(_ r: Recorder) {
    let t0: Locale.Script.Type = Locale.Script.self; _ = t0
    r.record("compiled", true)
}
