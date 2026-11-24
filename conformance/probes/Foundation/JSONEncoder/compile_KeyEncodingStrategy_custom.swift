// SPDX-License-Identifier: Apache-2.0
// Compile probe: the case custom(_:) takes a sendable function from a coding path to a key.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_KeyEncodingStrategy_custom(_ r: Recorder) {
    let f: (@escaping @Sendable ([any CodingKey]) -> any CodingKey) -> JSONEncoder.KeyEncodingStrategy = JSONEncoder.KeyEncodingStrategy.custom
    _ = f
    r.record("compiles", true)
}
