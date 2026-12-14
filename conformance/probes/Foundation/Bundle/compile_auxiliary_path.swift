// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_auxiliary_path(_ r: Recorder) {
    let _: (Bundle, String) -> String? = { $0.path(forAuxiliaryExecutable: $1) }
    r.record("compiles", true)
}
