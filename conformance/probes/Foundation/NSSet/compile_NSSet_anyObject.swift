// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.anyObject(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_anyObject(_ r: Recorder) {
    let f: (NSSet) -> Any? = { $0.anyObject() }
    _ = f
    r.record("compiled", true)
}
