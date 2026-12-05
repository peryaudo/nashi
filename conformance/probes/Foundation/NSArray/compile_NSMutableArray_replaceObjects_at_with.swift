// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.replaceObjects(at:with:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_replaceObjects_at_with(_ r: Recorder) {
    let f: (NSMutableArray, IndexSet, [Any]) -> Void = { $0.replaceObjects(at: $1, with: $2) }
    _ = f
    r.record("compiled", true)
}
