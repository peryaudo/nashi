// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_description: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_description(_ r: Recorder) {
    let f: (NSOrderedSet) -> String = { $0.description }
    _ = f
    r.record("compiled", true)
}
