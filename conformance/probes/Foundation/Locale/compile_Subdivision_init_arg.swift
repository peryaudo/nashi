// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Subdivision_init_arg(_ r: Recorder) {
    let f0: (String) -> Locale.Subdivision = Locale.Subdivision.init(_:); _ = f0
    r.record("compiled", true)
}
