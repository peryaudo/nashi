// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_privateFrameworksURL(_ r: Recorder) {
    let _: (Bundle) -> URL? = { $0.privateFrameworksURL }
    r.record("compiles", true)
}
