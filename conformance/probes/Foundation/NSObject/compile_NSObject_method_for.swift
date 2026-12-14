// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.method(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_method_for(_ r: Recorder) {
    let f: (NSObject, Selector?) -> IMP? = { $0.method(for: $1) }
    _ = f
    r.record("compiled", true)
}
