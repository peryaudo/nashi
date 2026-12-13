// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExtensionItem: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSExtensionItem(_ r: Recorder) {
    let type: AnyObject.Type = NSExtensionItem.self
    _ = type
    r.record("compiled", true)
}
