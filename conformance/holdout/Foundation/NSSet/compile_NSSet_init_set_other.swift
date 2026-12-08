// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(set:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_set_other(_ r: Recorder) {
    let v: Set<AnyHashable> = [AnyHashable(3)]
    let s: NSSet = NSSet(set: v)
    _ = s
    r.record("compiled", true)
}
