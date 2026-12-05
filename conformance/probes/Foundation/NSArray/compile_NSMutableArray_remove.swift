// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.remove(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_remove(_ r: Recorder) {
    let f: (NSMutableArray, Any) -> Void = { $0.remove($1) }
    _ = f
    r.record("compiled", true)
}
