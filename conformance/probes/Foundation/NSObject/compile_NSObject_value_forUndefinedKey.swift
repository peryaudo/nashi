// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.value(forUndefinedKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_value_forUndefinedKey(_ r: Recorder) {
    let f: (NSObject, String) -> Any? = { $0.value(forUndefinedKey: $1) }
    _ = f
    r.record("compiled", true)
}
