// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.mutableArrayValue(forKeyPath:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_mutableArrayValue_forKeyPath(_ r: Recorder) {
    let f: (NSObject, String) -> NSMutableArray = { $0.mutableArrayValue(forKeyPath: $1) }
    _ = f
    r.record("compiled", true)
}
