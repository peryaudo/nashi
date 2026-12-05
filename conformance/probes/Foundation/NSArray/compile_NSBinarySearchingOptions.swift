// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions(_ r: Recorder) {
    let t: NSBinarySearchingOptions.Type = NSBinarySearchingOptions.self
    let value: NSBinarySearchingOptions = []
    _ = (t, value)
    r.record("compiled", true)
}
