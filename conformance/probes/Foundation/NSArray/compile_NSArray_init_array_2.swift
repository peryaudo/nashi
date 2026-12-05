// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(array:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_array_2(_ r: Recorder) {
    let f: (NSArray) -> NSArray = NSArray.init(array:)
    _ = f
    r.record("compiled", true)
}
