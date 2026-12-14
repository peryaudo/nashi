// SPDX-License-Identifier: Apache-2.0
// Compile probe of _KeyValueCodingAndObserving.didChangeValue(for:): the declaration api-docs records.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc dynamic var value: Int = 0
}

func probe_Foundation_KVO_compile__KeyValueCodingAndObserving_didChangeValue_for(_ r: Recorder) {
    let f: (Target) -> Void = { $0.didChangeValue(for: \.value) }
    _ = f
    r.record("compiled", true)
}
