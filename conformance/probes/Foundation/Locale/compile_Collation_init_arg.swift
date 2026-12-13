// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_Collation_init_arg(_ r: Recorder) {
    let f0: (String) -> Locale.Collation = Locale.Collation.init(_:); _ = f0
    r.record("compiled", true)
}
