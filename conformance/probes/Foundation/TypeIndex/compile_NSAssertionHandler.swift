// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAssertionHandler: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSAssertionHandler(_ r: Recorder) {
    let type: AnyObject.Type = NSAssertionHandler.self
    _ = type
    r.record("compiled", true)
}
