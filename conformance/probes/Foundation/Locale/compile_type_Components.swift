// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_type_Components(_ r: Recorder) {
    let t0: Locale.Components.Type = Locale.Components.self; _ = t0
    r.record("compiled", true)
}
