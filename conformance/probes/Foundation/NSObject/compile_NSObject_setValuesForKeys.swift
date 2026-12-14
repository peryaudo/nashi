// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.setValuesForKeys(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_setValuesForKeys(_ r: Recorder) {
    let f: (NSObject, [String: Any]) -> Void = { $0.setValuesForKeys($1) }
    _ = f
    r.record("compiled", true)
}
