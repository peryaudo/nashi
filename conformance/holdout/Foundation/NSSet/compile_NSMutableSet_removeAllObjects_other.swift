// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.removeAllObjects(), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_removeAllObjects_other(_ r: Recorder) {
    let m = NSMutableSet()
    m.removeAllObjects()
    r.record("compiled", true)
}
