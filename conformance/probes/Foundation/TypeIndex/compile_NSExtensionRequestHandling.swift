// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSExtensionRequestHandling: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSExtensionRequestHandling(_ r: Recorder) {
    func check<T: NSExtensionRequestHandling>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
