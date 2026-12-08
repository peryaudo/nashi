// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.isEqual(to:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_isEqual_to_other(_ r: Recorder) {
    let b: Bool = NSSet().isEqual(to: [])
    _ = b
    r.record("compiled", true)
}
