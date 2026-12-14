// SPDX-License-Identifier: Apache-2.0
// Compile probe of _KeyValueCodingAndObserving.willChangeValue(for:): the declaration api-docs records.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc dynamic var value: Int = 0
}

func probe_Foundation_KVO_compile__KeyValueCodingAndObserving_willChangeValue_for(_ r: Recorder) {
    let f: (Target) -> Void = { $0.willChangeValue(for: \.value) }
    _ = f
    r.record("compiled", true)
}
