// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.replaceObjects(in:withObjectsFrom:range:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_replaceObjects_in_withObjectsFrom_range(_ r: Recorder) {
    let f: (NSMutableArray, NSRange, [Any], NSRange) -> Void = { $0.replaceObjects(in: $1, withObjectsFrom: $2, range: $3) }
    _ = f
    r.record("compiled", true)
}
