// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_resourcePath(_ r: Recorder) {
    let _: (Bundle) -> String? = { $0.resourcePath }
    r.record("compiles", true)
}
