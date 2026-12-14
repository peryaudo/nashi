// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.dictionaryWithValues(forKeys:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_dictionaryWithValues_forKeys(_ r: Recorder) {
    let f: (NSObject, [String]) -> [String: Any] = { $0.dictionaryWithValues(forKeys: $1) }
    _ = f
    r.record("compiled", true)
}
