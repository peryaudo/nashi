// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.willChange(_:valuesAt:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSObject_willChange_valuesAt_forKey(_ r: Recorder) {
    let f: (NSObject, NSKeyValueChange, IndexSet, String) -> Void = { $0.willChange($1, valuesAt: $2, forKey: $3) }
    _ = f
    r.record("compiled", true)
}
