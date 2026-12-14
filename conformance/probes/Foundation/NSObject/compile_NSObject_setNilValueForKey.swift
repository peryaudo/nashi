// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.setNilValueForKey(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_setNilValueForKey(_ r: Recorder) {
    let f: (NSObject, String) -> Void = { $0.setNilValueForKey($1) }
    _ = f
    r.record("compiled", true)
}
