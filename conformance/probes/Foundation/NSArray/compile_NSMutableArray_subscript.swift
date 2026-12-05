// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.subscript(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_subscript(_ r: Recorder) {
    let set: (NSMutableArray, Int, Any) -> Void = { $0[$1] = $2 }
    _ = set
    r.record("compiled", true)
}
