// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.mutableOrderedSetValue(forKeyPath:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_mutableOrderedSetValue_forKeyPath(_ r: Recorder) {
    let f: (NSObject, String) -> NSMutableOrderedSet = { $0.mutableOrderedSetValue(forKeyPath: $1) }
    _ = f
    r.record("compiled", true)
}
