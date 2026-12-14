// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.removeObserver(_:forKeyPath:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_removeObserver_forKeyPath(_ r: Recorder) {
    let f: (NSObject, NSObject, String) -> Void = { $0.removeObserver($1, forKeyPath: $2) }
    _ = f
    r.record("compiled", true)
}
