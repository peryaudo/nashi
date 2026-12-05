// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.indexesOfObjects(options:passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_indexesOfObjects_options_passingTest(_ r: Recorder) {
    let f: (NSArray) -> (NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> IndexSet = NSArray.indexesOfObjects(options:passingTest:)
    let g: (NSArray) -> IndexSet = { $0.indexesOfObjects(options: [], passingTest: { _, _, _ in true }) }
    _ = (f, g)
    r.record("compiled", true)
}
