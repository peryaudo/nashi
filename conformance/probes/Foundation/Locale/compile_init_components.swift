// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_init_components(_ r: Recorder) {
    let f0: (Locale.Components) -> Locale = Locale.init(components:); _ = f0
    r.record("compiled", true)
}
