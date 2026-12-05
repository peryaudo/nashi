// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.indexOfObject(passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_indexOfObject_passingTest(_ r: Recorder) {
    let f: (NSArray) -> ((Any, Int, UnsafeMutablePointer<ObjCBool>) -> Bool) -> Int = NSArray.indexOfObject(passingTest:)
    _ = f
    r.record("compiled", true)
}
