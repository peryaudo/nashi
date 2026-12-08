// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.adding(_:), reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_adding_other(_ r: Recorder) {
    let x: Set<AnyHashable> = NSSet().adding(NSNumber(value: 2))
    _ = x
    r.record("compiled", true)
}
