// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingCustomization: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueObservingCustomization(_ r: Recorder) {
    let type: Any.Type = (any NSKeyValueObservingCustomization).self
    _ = type
    r.record("compiled", true)
}
