// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Bundle_compile_class_url(_ r: Recorder) {
    let _: (String?, String?, String?, URL) -> URL? = { Bundle.url(forResource: $0, withExtension: $1, subdirectory: $2, in: $3) }
    r.record("compiles", true)
}
