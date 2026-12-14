// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingCustomization.keyPathsAffectingValue(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingCustomization_keyPathsAffectingValue_for(_ r: Recorder) {
    func f<T: NSKeyValueObservingCustomization>(_ t: T.Type, _ k: AnyKeyPath) -> Set<AnyKeyPath> { t.keyPathsAffectingValue(for: k) }
    r.record("compiled", true)
}
