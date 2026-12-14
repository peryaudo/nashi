// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_privateFrameworksPath(_ r: Recorder) {
    let _: (Bundle) -> String? = { $0.privateFrameworksPath }
    r.record("compiles", true)
}
