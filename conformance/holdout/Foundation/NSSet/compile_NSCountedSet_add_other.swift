// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.add(_:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_add_other(_ r: Recorder) {
    let c = NSCountedSet(capacity: 0)
    c.add(NSNumber(value: 4))
    r.record("compiled", true)
}
