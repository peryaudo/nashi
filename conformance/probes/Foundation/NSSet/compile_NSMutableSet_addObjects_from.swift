// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.addObjects(from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_addObjects_from(_ r: Recorder) {
    let f: (NSMutableSet, [Any]) -> Void = { $0.addObjects(from: $1) }
    _ = f
    r.record("compiled", true)
}
