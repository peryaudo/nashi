// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.subscript(_:) with a key of type Any, read: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_subscript_3(_ r: Recorder) {
    let f: (NSDictionary, Any) -> Any? = { $0[$1] }
    _ = f
    r.record("compiled", true)
}
