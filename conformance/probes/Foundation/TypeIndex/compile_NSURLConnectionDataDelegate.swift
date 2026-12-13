// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSURLConnectionDataDelegate: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSURLConnectionDataDelegate(_ r: Recorder) {
    func check<T: NSURLConnectionDataDelegate>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
