// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_index_ofObjectAt_options_passingTest: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_index_ofObjectAt_options_passingTest(_ r: Recorder) {
    let f: (NSOrderedSet, IndexSet, NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int = { $0.index(ofObjectAt: $1, options: $2, passingTest: $3) }
    _ = f
    r.record("compiled", true)
}
