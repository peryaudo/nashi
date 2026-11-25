// SPDX-License-Identifier: Apache-2.0
// Compile probe: PropertyListEncoder is a class whose instances can be sent.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_compile_type_PropertyListEncoder(_ r: Recorder) {
    func need<T: AnyObject & Sendable>(_: T.Type) {}
    need(PropertyListEncoder.self)
    let e: PropertyListEncoder = PropertyListEncoder()
    _ = e
    r.record("compiles", true)
}
