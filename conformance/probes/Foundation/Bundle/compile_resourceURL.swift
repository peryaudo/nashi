// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_resourceURL(_ r: Recorder) {
    let _: (Bundle) -> URL? = { $0.resourceURL }
    r.record("compiles", true)
}
