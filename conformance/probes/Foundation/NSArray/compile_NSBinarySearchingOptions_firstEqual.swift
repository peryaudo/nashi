// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions.firstEqual: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_firstEqual(_ r: Recorder) {
    let f: NSBinarySearchingOptions = NSBinarySearchingOptions.firstEqual
    _ = f
    r.record("compiled", true)
}
