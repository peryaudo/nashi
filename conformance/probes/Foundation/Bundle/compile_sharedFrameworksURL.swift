// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_sharedFrameworksURL(_ r: Recorder) {
    let _: (Bundle) -> URL? = { $0.sharedFrameworksURL }
    r.record("compiles", true)
}
