// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_auxiliary_url(_ r: Recorder) {
    let _: (Bundle, String) -> URL? = { $0.url(forAuxiliaryExecutable: $1) }
    r.record("compiles", true)
}
