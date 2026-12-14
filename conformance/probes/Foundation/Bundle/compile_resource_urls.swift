// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_resource_urls(_ r: Recorder) {
    let _: (Bundle, String?, String?) -> [URL]? = { $0.urls(forResourcesWithExtension: $1, subdirectory: $2) }
    r.record("compiles", true)
}
