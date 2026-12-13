// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSURLConnectionDownloadDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSURLConnectionDownloadDelegate(_ r: Recorder) {
    let type: Any.Type = (any NSURLConnectionDownloadDelegate).self
    _ = type
    r.record("compiled", true)
}
