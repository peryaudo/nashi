// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.init(capacity:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_init_capacity(_ r: Recorder) {
    let f: (Int) -> NSMutableSet = { NSMutableSet(capacity: $0) }
    _ = f
    r.record("compiled", true)
}
