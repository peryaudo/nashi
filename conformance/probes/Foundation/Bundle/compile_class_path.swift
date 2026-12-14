// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_class_path(_ r: Recorder) {
    let _: (String?, String?, String) -> String? = { Bundle.path(forResource: $0, ofType: $1, inDirectory: $2) }
    r.record("compiles", true)
}
