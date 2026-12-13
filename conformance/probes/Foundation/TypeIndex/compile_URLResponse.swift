// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLResponse: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLResponse(_ r: Recorder) {
    let type: AnyObject.Type = URLResponse.self
    _ = type
    r.record("compiled", true)
}
