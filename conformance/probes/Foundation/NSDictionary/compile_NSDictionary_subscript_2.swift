// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDictionary.subscript(_:) with a key of type any NSCopying and a setter (compiled, never called): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSDictionary_subscript_2(_ r: Recorder) {
    let f: (NSDictionary, any NSCopying, Any?) -> Void = { $0[$1] = $2 }
    _ = f
    r.record("compiled", true)
}
