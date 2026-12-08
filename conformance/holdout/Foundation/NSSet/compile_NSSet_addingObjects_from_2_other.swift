// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.addingObjects(from:) taking [Any], reached by a direct call: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_addingObjects_from_2_other(_ r: Recorder) {
    let x: Set<AnyHashable> = NSSet().addingObjects(from: [NSNumber(value: 2)] as [Any])
    _ = x
    r.record("compiled", true)
}
