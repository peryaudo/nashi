// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_sharedSupportPath(_ r: Recorder) {
    let _: (Bundle) -> String? = { $0.sharedSupportPath }
    r.record("compiles", true)
}
