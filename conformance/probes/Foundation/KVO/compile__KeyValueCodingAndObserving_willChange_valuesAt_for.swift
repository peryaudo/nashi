// SPDX-License-Identifier: Apache-2.0
// Compile probe of _KeyValueCodingAndObserving.willChange(_:valuesAt:for:): the declaration api-docs records.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc dynamic var value: Int = 0
}

func probe_Foundation_KVO_compile__KeyValueCodingAndObserving_willChange_valuesAt_for(_ r: Recorder) {
    let f: (Target, NSKeyValueChange, IndexSet) -> Void = { $0.willChange($1, valuesAt: $2, for: \.value) }
    _ = f
    r.record("compiled", true)
}
