// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_localized_url(_ r: Recorder) {
    let _: (Bundle, String?, String?, String?, String?) -> URL? = { $0.url(forResource: $1, withExtension: $2, subdirectory: $3, localization: $4) }
    r.record("compiles", true)
}
