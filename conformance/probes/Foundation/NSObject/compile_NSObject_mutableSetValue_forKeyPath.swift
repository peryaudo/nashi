// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.mutableSetValue(forKeyPath:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_mutableSetValue_forKeyPath(_ r: Recorder) {
    let f: (NSObject, String) -> NSMutableSet = { $0.mutableSetValue(forKeyPath: $1) }
    _ = f
    r.record("compiled", true)
}
