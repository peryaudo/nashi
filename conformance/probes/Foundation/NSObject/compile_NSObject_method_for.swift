// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject.method(for:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_NSObject_method_for(_ r: Recorder) {
    let f = { (o: NSObject, s: Selector) in o.method(for: s) }
    _ = f
    r.record("compiled", true)
}
