// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableDictionary.subscript(_:) with a key of type Any, read and set: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSMutableDictionary_subscript(_ r: Recorder) {
    let get: (NSMutableDictionary, Any) -> Any? = { $0[$1] }
    let set: (NSMutableDictionary, Any, Any?) -> Void = { $0[$1] = $2 }
    _ = (get, set)
    r.record("compiled", true)
}
