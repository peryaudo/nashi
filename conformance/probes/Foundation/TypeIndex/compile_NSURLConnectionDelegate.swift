// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSURLConnectionDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSURLConnectionDelegate(_ r: Recorder) {
    func check<T: NSURLConnectionDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
