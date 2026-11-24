// SPDX-License-Identifier: Apache-2.0
// Compile probe: nonConformingFloatEncodingStrategy can be read and written.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_nonConformingFloatEncodingStrategy(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<JSONEncoder, JSONEncoder.NonConformingFloatEncodingStrategy> = \.nonConformingFloatEncodingStrategy
    _ = k
    r.record("compiles", true)
}
