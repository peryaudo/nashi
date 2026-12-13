// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBundleResourceRequest: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSBundleResourceRequest(_ r: Recorder) {
    let type: AnyObject.Type = NSBundleResourceRequest.self
    _ = type
    r.record("compiled", true)
}
