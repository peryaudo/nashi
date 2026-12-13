// SPDX-License-Identifier: Apache-2.0
// Compile probe of URLSessionTask: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_URLSessionTask(_ r: Recorder) {
    let type: AnyObject.Type = URLSessionTask.self
    _ = type
    r.record("compiled", true)
}
