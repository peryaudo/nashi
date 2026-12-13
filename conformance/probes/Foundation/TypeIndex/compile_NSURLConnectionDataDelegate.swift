// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSURLConnectionDataDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSURLConnectionDataDelegate(_ r: Recorder) {
    let type: Any.Type = (any NSURLConnectionDataDelegate).self
    _ = type
    r.record("compiled", true)
}
