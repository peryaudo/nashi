// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.setArray(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_setArray(_ r: Recorder) {
    let f: (NSMutableArray, [Any]) -> Void = { $0.setArray($1) }
    _ = f
    r.record("compiled", true)
}
