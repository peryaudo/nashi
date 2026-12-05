// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions.insertionIndex: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_insertionIndex(_ r: Recorder) {
    let f: NSBinarySearchingOptions = NSBinarySearchingOptions.insertionIndex
    _ = f
    r.record("compiled", true)
}
