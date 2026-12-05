// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.subscript(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_subscript_2(_ r: Recorder) {
    let set: (NSArray, Int, Any) -> Void = { $0[$1] = $2 }
    _ = set
    r.record("compiled", true)
}
