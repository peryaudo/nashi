// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.value(forKeyPath:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_value_forKeyPath(_ r: Recorder) {
    let f: (NSObject, String) -> Any? = { $0.value(forKeyPath: $1) }
    _ = f
    r.record("compiled", true)
}
