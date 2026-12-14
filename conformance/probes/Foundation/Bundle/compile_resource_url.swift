// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_resource_url(_ r: Recorder) {
    let _: (Bundle, String?, String?) -> URL? = { $0.url(forResource: $1, withExtension: $2) }
    r.record("compiles", true)
}
