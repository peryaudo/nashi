// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSURLConnection: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSURLConnection(_ r: Recorder) {
    let type: AnyObject.Type = NSURLConnection.self
    _ = type
    r.record("compiled", true)
}
