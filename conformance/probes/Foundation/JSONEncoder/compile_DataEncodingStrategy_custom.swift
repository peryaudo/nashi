// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case custom(_:) takes a sendable throwing function of data and an encoder.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_DataEncodingStrategy_custom(_ r: Recorder) {
    let f: (@escaping @Sendable (Data, any Encoder) throws -> Void) -> JSONEncoder.DataEncodingStrategy = JSONEncoder.DataEncodingStrategy.custom
    _ = f
    r.record("compiles", true)
}
