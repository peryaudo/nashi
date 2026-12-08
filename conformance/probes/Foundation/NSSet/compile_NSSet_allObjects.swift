// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.allObjects: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_allObjects(_ r: Recorder) {
    let f: (NSSet) -> [Any] = { $0.allObjects }
    _ = f
    r.record("compiled", true)
}
