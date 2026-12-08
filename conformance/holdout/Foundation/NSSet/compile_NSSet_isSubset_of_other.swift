// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.isSubset(of:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_isSubset_of_other(_ r: Recorder) {
    let b: Bool = NSSet().isSubset(of: [AnyHashable(1)])
    _ = b
    r.record("compiled", true)
}
