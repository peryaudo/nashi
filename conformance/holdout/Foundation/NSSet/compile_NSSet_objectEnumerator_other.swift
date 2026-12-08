// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.objectEnumerator(), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_objectEnumerator_other(_ r: Recorder) {
    let e: NSEnumerator = NSSet().objectEnumerator()
    _ = e
    r.record("compiled", true)
}
