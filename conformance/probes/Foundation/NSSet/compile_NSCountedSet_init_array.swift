// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.init(array:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_init_array(_ r: Recorder) {
    let f: ([Any]) -> NSCountedSet = { NSCountedSet(array: $0) }
    _ = f
    r.record("compiled", true)
}
