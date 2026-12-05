// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions.lastEqual, in another form than the public probe compile_NSBinarySearchingOptions_lastEqual.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_lastEqual_other(_ r: Recorder) {
    let f: NSBinarySearchingOptions = [.lastEqual]
    _ = f
    r.record("compiled", true)
}
