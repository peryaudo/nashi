// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.automaticallyNotifiesObservers(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_automaticallyNotifiesObservers_forKey(_ r: Recorder) {
    let f: (String) -> Bool = { NSObject.automaticallyNotifiesObservers(forKey: $0) }
    _ = f
    r.record("compiled", true)
}
