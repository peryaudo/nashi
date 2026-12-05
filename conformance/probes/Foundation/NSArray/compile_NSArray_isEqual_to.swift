// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.isEqual(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_isEqual_to(_ r: Recorder) {
    let f: (NSArray, [Any]) -> Bool = { $0.isEqual(to: $1) }
    _ = f
    r.record("compiled", true)
}
