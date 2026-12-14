// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.mutableArrayValue(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_mutableArrayValue_forKey(_ r: Recorder) {
    let f: (NSObject, String) -> NSMutableArray = { $0.mutableArrayValue(forKey: $1) }
    _ = f
    r.record("compiled", true)
}
