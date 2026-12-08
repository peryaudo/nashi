// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.init(objects:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_init_objects_other(_ r: Recorder) {
    let s: NSSet = NSSet(objects: "p", "q", "r")
    _ = s
    r.record("compiled", true)
}
