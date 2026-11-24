// SPDX-License-Identifier: Apache-2.0
// Compile probe: DateEncodingStrategy is a type whose values can be sent.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_type_DateEncodingStrategy(_ r: Recorder) {
    func need<T: Sendable>(_: T.Type) {}
    need(JSONEncoder.DateEncodingStrategy.self)
    r.record("compiles", true)
}
