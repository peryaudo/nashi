// SPDX-License-Identifier: Apache-2.0
// Compile probe of _KeyValueCodingAndObserving.observe(_:options:changeHandler:): the declaration api-docs records.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc dynamic var value: Int = 0
}

func probe_Foundation_KVO_compile__KeyValueCodingAndObserving_observe_options_changeHandler(_ r: Recorder) {
    let f: (Target) -> NSKeyValueObservation = {
        $0.observe(\.value, options: [.new]) { (_: Target, _: NSKeyValueObservedChange<Int>) in }
    }
    let g: (Target) -> NSKeyValueObservation = { $0.observe(\.value) { _, _ in } }
    _ = (f, g)
    r.record("compiled", true)
}
