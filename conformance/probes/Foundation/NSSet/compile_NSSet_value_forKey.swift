// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.value(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_value_forKey(_ r: Recorder) {
    let f: (NSSet, String) -> Any = { $0.value(forKey: $1) }
    _ = f
    r.record("compiled", true)
}
