// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSItemProvider: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSItemProvider(_ r: Recorder) {
    let type: AnyObject.Type = NSItemProvider.self
    _ = type
    r.record("compiled", true)
}
