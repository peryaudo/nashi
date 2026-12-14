// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_localized_path(_ r: Recorder) {
    let _: (Bundle, String?, String?, String?, String?) -> String? = { $0.path(forResource: $1, ofType: $2, inDirectory: $3, forLocalization: $4) }
    r.record("compiles", true)
}
