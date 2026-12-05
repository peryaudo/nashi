// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.indexesOfObjects(at:options:passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_indexesOfObjects_at_options_passingTest(_ r: Recorder) {
    let f: (NSArray) -> (IndexSet, NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet = NSArray.indexesOfObjects(at:options:passingTest:)
    let g: (NSArray) -> IndexSet = { $0.indexesOfObjects(at: IndexSet(), passingTest: { _, _, _ in true }) }
    _ = (f, g)
    r.record("compiled", true)
}
