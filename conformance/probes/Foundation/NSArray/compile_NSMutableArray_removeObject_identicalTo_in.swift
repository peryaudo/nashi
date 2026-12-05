// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeObject(identicalTo:in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeObject_identicalTo_in(_ r: Recorder) {
    let f: (NSMutableArray, Any, NSRange) -> Void = { $0.removeObject(identicalTo: $1, in: $2) }
    _ = f
    r.record("compiled", true)
}
