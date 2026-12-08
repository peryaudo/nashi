// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.allObjects, reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_allObjects_other(_ r: Recorder) {
    let a: [Any] = NSSet().allObjects
    _ = a
    r.record("compiled", true)
}
