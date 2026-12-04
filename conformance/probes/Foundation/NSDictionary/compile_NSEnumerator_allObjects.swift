// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerator.allObjects: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerator_allObjects(_ r: Recorder) {
    let f: (NSEnumerator) -> [Any] = { $0.allObjects }
    _ = f
    r.record("compiled", true)
}
