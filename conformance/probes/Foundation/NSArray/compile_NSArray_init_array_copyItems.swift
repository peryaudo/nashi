// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.init(array:copyItems:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_init_array_copyItems(_ r: Recorder) {
    let f: ([Any], Bool) -> NSArray = NSArray.init(array:copyItems:)
    _ = f
    r.record("compiled", true)
}
