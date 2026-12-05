// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.indexOfObject(options:passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_indexOfObject_options_passingTest(_ r: Recorder) {
    let f: (NSArray) -> (NSEnumerationOptions, (Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int = NSArray.indexOfObject(options:passingTest:)
    let g: (NSArray) -> Int = { $0.indexOfObject(options: [], passingTest: { _, _, _ in true }) }
    _ = (f, g)
    r.record("compiled", true)
}
