// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_resource_paths(_ r: Recorder) {
    let _: (Bundle, String?, String?) -> [String] = { $0.paths(forResourcesOfType: $1, inDirectory: $2) }
    r.record("compiles", true)
}
