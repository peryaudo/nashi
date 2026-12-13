// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_type_Locale(_ r: Recorder) {
    let t0: Locale.Type = Locale.self; _ = t0
    let m0: (String) -> Locale = Locale.init(identifier:); _ = m0
    r.record("compiled", true)
}
