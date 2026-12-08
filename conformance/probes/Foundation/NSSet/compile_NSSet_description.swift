// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.description: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_description(_ r: Recorder) {
    let f: (NSSet) -> String = { $0.description }
    _ = f
    r.record("compiled", true)
}
