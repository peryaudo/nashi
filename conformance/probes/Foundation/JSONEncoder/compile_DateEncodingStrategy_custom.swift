// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case custom(_:) takes a sendable throwing function of a date and an encoder.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DateEncodingStrategy_custom(_ r: Recorder) {
    let f: (@escaping @Sendable (Date, any Encoder) throws -> Void) -> JSONEncoder.DateEncodingStrategy = JSONEncoder.DateEncodingStrategy.custom
    _ = f
    r.record("compiles", true)
}
