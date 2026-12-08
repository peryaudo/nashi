// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_index_ofObjectPassingTest: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_index_ofObjectPassingTest(_ r: Recorder) {
    let f: (NSOrderedSet) -> ((Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int = NSOrderedSet.index(ofObjectPassingTest:)
    _ = f
    r.record("compiled", true)
}
