// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_indexes_ofObjectsPassingTest: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_indexes_ofObjectsPassingTest(_ r: Recorder) {
    let f: (NSOrderedSet) -> ((Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet = NSOrderedSet.indexes(ofObjectsPassingTest:)
    _ = f
    r.record("compiled", true)
}
