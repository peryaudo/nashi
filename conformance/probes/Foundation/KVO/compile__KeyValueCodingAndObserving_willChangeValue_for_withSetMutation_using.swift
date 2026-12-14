// SPDX-License-Identifier: Apache-2.0
// Compile probe of _KeyValueCodingAndObserving.willChangeValue(for:withSetMutation:using:): the declaration api-docs records.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc dynamic var value: Int = 0
}

func probe_Foundation_KVO_compile__KeyValueCodingAndObserving_willChangeValue_for_withSetMutation_using(_ r: Recorder) {
    let f: (Target, NSKeyValueSetMutationKind, Set<Int>) -> Void = { $0.willChangeValue(for: \.value, withSetMutation: $1, using: $2) }
    _ = f
    r.record("compiled", true)
}
