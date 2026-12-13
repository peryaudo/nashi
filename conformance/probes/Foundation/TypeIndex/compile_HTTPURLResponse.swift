// SPDX-License-Identifier: Apache-2.0
// Compile probe of HTTPURLResponse: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_HTTPURLResponse(_ r: Recorder) {
    let type: AnyObject.Type = HTTPURLResponse.self
    _ = type
    r.record("compiled", true)
}
