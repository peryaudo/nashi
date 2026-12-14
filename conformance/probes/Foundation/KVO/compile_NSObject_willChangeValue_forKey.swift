// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.willChangeValue(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_willChangeValue_forKey(_ r: Recorder) {
    let f: (NSObject, String) -> Void = { $0.willChangeValue(forKey: $1) }
    _ = f
    r.record("compiled", true)
}
