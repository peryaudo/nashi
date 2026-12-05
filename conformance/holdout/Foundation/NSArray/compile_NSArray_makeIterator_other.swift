// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.makeIterator(), in another form than the public probe compile_NSArray_makeIterator.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_makeIterator_other(_ r: Recorder) {
    var it: NSFastEnumerationIterator = NSArray().makeIterator()
    let x: Any? = it.next()
    _ = x
    r.record("compiled", true)
}
