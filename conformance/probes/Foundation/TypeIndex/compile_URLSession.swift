// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLSession: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLSession(_ r: Recorder) {
    let type: AnyObject.Type = URLSession.self
    _ = type
    r.record("compiled", true)
}
