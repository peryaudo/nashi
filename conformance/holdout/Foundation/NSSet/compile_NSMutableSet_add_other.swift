// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.add(_:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_add_other(_ r: Recorder) {
    let m = NSMutableSet()
    m.add(NSNumber(value: 4))
    r.record("compiled", true)
}
