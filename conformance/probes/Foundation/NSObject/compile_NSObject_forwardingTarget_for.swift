// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.forwardingTarget(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_forwardingTarget_for(_ r: Recorder) {
    let f: (NSObject, Selector) -> Any? = { $0.forwardingTarget(for: $1) }
    _ = f
    r.record("compiled", true)
}
