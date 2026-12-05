// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.setValue(_:forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_setValue_forKey(_ r: Recorder) {
    let f: (NSArray, Any?, String) -> Void = { $0.setValue($1, forKey: $2) }
    _ = f
    r.record("compiled", true)
}
