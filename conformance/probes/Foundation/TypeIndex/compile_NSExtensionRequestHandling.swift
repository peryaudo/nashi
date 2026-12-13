// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExtensionRequestHandling: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSExtensionRequestHandling(_ r: Recorder) {
    let type: Any.Type = (any NSExtensionRequestHandling).self
    _ = type
    r.record("compiled", true)
}
