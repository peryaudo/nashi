// SPDX-License-Identifier: Apache-2.0
// Compile probe: NonConformingFloatEncodingStrategy is a type whose values can be sent.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_type_NonConformingFloatEncodingStrategy(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(JSONEncoder.NonConformingFloatEncodingStrategy.self)
    r.record("compiles", true)
}
