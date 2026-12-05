// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.lastObject, in another form than the public probe compile_NSArray_lastObject.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_lastObject_other(_ r: Recorder) {
    let x: Any? = NSArray().lastObject
    _ = x
    r.record("compiled", true)
}
