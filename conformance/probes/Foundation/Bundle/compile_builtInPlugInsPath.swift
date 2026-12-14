// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_builtInPlugInsPath(_ r: Recorder) {
    let _: (Bundle) -> String? = { $0.builtInPlugInsPath }
    r.record("compiles", true)
}
