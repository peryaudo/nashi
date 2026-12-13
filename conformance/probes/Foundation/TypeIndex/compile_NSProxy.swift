// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSProxy: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSProxy(_ r: Recorder) {
    let type: AnyObject.Type = NSProxy.self
    _ = type
    r.record("compiled", true)
}
