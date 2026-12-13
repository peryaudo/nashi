// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCache: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSCache(_ r: Recorder) {
    let type: AnyObject.Type = NSCache.self
    _ = type
    r.record("compiled", true)
}
