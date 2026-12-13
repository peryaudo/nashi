// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExtensionContext: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSExtensionContext(_ r: Recorder) {
    let type: AnyObject.Type = NSExtensionContext.self
    _ = type
    r.record("compiled", true)
}
