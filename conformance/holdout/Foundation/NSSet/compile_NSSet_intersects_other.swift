// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.intersects(_:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_intersects_other(_ r: Recorder) {
    let b: Bool = NSSet().intersects([AnyHashable(1)])
    _ = b
    r.record("compiled", true)
}
