// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.value(forKey:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_value_forKey(_ r: Recorder) {
    let f: (NSArray, String) -> Any = { $0.value(forKey: $1) }
    _ = f
    r.record("compiled", true)
}
