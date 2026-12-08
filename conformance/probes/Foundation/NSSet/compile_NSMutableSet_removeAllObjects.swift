// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.removeAllObjects(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_removeAllObjects(_ r: Recorder) {
    let f: (NSMutableSet) -> Void = { $0.removeAllObjects() }
    _ = f
    r.record("compiled", true)
}
