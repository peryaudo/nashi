// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.init(array:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_init_array_other(_ r: Recorder) {
    let c: NSCountedSet = NSCountedSet(array: [NSNumber(value: 4)])
    _ = c
    r.record("compiled", true)
}
