// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.init(capacity:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_init_capacity_other(_ r: Recorder) {
    let m: NSMutableSet = NSMutableSet(capacity: 4)
    _ = m
    r.record("compiled", true)
}
