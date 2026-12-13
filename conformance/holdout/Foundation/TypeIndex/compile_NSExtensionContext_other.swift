// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExtensionContext as a metatype value.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSExtensionContext_other(_ r: Recorder) {
    let type: Any.Type = NSExtensionContext.self
    r.record("isType", type == type)
}
