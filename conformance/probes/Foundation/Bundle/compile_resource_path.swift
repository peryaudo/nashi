// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_resource_path(_ r: Recorder) {
    let _: (Bundle, String?, String?) -> String? = { $0.path(forResource: $1, ofType: $2) }
    r.record("compiles", true)
}
