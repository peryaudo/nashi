// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeObject(identicalTo:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeObject_identicalTo(_ r: Recorder) {
    let f: (NSMutableArray, Any) -> Void = { $0.removeObject(identicalTo: $1) }
    _ = f
    r.record("compiled", true)
}
