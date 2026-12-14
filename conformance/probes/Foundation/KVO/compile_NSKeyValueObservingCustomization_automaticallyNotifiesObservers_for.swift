// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingCustomization.automaticallyNotifiesObservers(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingCustomization_automaticallyNotifiesObservers_for(_ r: Recorder) {
    func f<T: NSKeyValueObservingCustomization>(_ t: T.Type, _ k: AnyKeyPath) -> Bool { t.automaticallyNotifiesObservers(for: k) }
    r.record("compiled", true)
}
