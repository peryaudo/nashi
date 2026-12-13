// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableURLRequest: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSMutableURLRequest(_ r: Recorder) {
    let type: AnyObject.Type = NSMutableURLRequest.self
    _ = type
    r.record("compiled", true)
}
