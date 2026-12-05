// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.indexesOfObjects(passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_indexesOfObjects_passingTest(_ r: Recorder) {
    let f: (NSArray) -> ((Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet = NSArray.indexesOfObjects(passingTest:)
    _ = f
    r.record("compiled", true)
}
