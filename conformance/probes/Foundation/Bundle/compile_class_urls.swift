// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_class_urls(_ r: Recorder) {
    let _: (String?, String?, URL) -> [URL]? = { Bundle.urls(forResourcesWithExtension: $0, subdirectory: $1, in: $2) }
    r.record("compiles", true)
}
