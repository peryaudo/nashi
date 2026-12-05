// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions.lastEqual: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_lastEqual(_ r: Recorder) {
    let f: NSBinarySearchingOptions = NSBinarySearchingOptions.lastEqual
    _ = f
    r.record("compiled", true)
}
