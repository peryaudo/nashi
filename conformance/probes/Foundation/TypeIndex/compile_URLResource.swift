// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLResource: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLResource(_ r: Recorder) {
    let type: Any.Type = URLResource.self
    _ = type
    r.record("compiled", true)
}
