// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.mutableSetValue(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_mutableSetValue_forKey(_ r: Recorder) {
    let f: (NSObject, String) -> NSMutableSet = { $0.mutableSetValue(forKey: $1) }
    _ = f
    r.record("compiled", true)
}
