// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.anyObject(), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_anyObject_other(_ r: Recorder) {
    let a: Any? = NSSet().anyObject()
    _ = a
    r.record("compiled", true)
}
