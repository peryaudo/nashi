// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingCustomization: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_TypeIndex_compile_NSKeyValueObservingCustomization(_ r: Recorder) {
    func check<T: NSKeyValueObservingCustomization>(_ type: T.Type) {}
    _ = check
    r.record("compiled", true)
}
