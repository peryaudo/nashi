// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet.add(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_add(_ r: Recorder) {
    let f: (NSMutableIndexSet, Int) -> Void = { $0.add($1) }
    _ = f
    r.record("compiled", true)
}
