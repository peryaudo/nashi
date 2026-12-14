// SPDX-License-Identifier: Apache-2.0
// Compile probe of class NSArray, in another form than the public probe compile_class_NSArray.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_class_NSArray_other(_ r: Recorder) {
    func count(_ a: NSArray?) -> Bool { a != nil }
    _ = count
    r.record("compiled", true)
}
