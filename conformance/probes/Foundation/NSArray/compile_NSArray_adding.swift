// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.adding(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_adding(_ r: Recorder) {
    let f: (NSArray, Any) -> [Any] = { $0.adding($1) }
    _ = f
    r.record("compiled", true)
}
