// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_localized_urls(_ r: Recorder) {
    let _: (Bundle, String?, String?, String?) -> [URL]? = { $0.urls(forResourcesWithExtension: $1, subdirectory: $2, localization: $3) }
    r.record("compiles", true)
}
