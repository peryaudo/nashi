// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.reverseObjectEnumerator(), in another form than the public probe compile_NSArray_reverseObjectEnumerator.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_reverseObjectEnumerator_other(_ r: Recorder) {
    let e: NSEnumerator = NSArray().reverseObjectEnumerator()
    _ = e
    r.record("compiled", true)
}
