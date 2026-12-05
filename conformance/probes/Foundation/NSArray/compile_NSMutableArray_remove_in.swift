// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.remove(_:in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_remove_in(_ r: Recorder) {
    let f: (NSMutableArray, Any, NSRange) -> Void = { $0.remove($1, in: $2) }
    _ = f
    r.record("compiled", true)
}
