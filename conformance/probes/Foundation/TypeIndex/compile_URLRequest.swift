// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLRequest: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLRequest(_ r: Recorder) {
    let type: Any.Type = URLRequest.self
    _ = type
    r.record("compiled", true)
}
