// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_indexes_options_ofObjectsPassingTest: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_indexes_options_ofObjectsPassingTest(_ r: Recorder) {
    let f: (NSOrderedSet, NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet = { $0.indexes(options: $1, ofObjectsPassingTest: $2) }
    _ = f
    r.record("compiled", true)
}
