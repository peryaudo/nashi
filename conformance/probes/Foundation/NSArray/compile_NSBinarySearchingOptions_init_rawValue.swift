// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSBinarySearchingOptions.init(rawValue:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSBinarySearchingOptions_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> NSBinarySearchingOptions = NSBinarySearchingOptions.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
