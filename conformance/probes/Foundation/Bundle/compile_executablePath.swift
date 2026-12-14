// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_executablePath(_ r: Recorder) {
    let _: (Bundle) -> String? = { $0.executablePath }
    r.record("compiles", true)
}
