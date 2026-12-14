// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_class_paths(_ r: Recorder) {
    let _: (String?, String) -> [String] = { Bundle.paths(forResourcesOfType: $0, inDirectory: $1) }
    r.record("compiles", true)
}
