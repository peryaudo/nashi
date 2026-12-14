// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.replaceObject(at:with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_replaceObject_at_with(_ r: Recorder) {
    let f: (NSMutableArray, Int, Any) -> Void = { $0.replaceObject(at: $1, with: $2) }
    _ = f
    r.record("compiled", true)
}
