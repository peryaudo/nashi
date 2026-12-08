// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.addObjects(from:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_addObjects_from_other(_ r: Recorder) {
    let m = NSMutableSet()
    m.addObjects(from: [NSNumber(value: 4)])
    r.record("compiled", true)
}
