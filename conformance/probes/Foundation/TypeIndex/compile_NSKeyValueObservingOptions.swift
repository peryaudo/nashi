// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueObservingOptions(_ r: Recorder) {
    let type: Any.Type = NSKeyValueObservingOptions.self
    _ = type
    r.record("compiled", true)
}
