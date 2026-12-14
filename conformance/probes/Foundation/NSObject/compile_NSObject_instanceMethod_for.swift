// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.instanceMethod(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_instanceMethod_for(_ r: Recorder) {
    let f: (Selector?) -> IMP? = { NSObject.instanceMethod(for: $0) }
    _ = f
    r.record("compiled", true)
}
