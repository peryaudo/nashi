// SPDX-License-Identifier: Apache-2.0
// Compile probe: JSONEncoder is a class whose instances can be sent.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_type_JSONEncoder(_ r: Recorder) {
    func need<T: AnyObject & Sendable>(_: T.Type) {}
    need(JSONEncoder.self)
    let e: JSONEncoder = JSONEncoder()
    _ = e
    r.record("compiles", true)
}
