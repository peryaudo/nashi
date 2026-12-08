// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_init_array_copyItems: the declaration api-docs records.
import Foundation
import ProbeKit

private func ms(_ s: String) -> NSMutableString { NSMutableString(string: s) }

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_init_array_copyItems(_ r: Recorder) {
    let f: ([Any], Bool) -> NSOrderedSet = { NSOrderedSet(array: $0, copyItems: $1) }
    _ = f
    r.record("compiled", true)
}
