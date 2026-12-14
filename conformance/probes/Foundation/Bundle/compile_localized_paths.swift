// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_localized_paths(_ r: Recorder) {
    let _: (Bundle, String?, String?, String?) -> [String] = { $0.paths(forResourcesOfType: $1, inDirectory: $2, forLocalization: $3) }
    r.record("compiles", true)
}
