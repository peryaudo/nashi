// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_index_ofObjectPassingTest_2: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_index_ofObjectPassingTest_2(_ r: Recorder) {
    let f: (NSOrderedSet, NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int = { $0.index($1, ofObjectPassingTest: $2) }
    _ = f
    r.record("compiled", true)
}
