// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.setValue(_:forUndefinedKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_setValue_forUndefinedKey(_ r: Recorder) {
    let f: (NSObject, Any?, String) -> Void = { $0.setValue($1, forUndefinedKey: $2) }
    _ = f
    r.record("compiled", true)
}
