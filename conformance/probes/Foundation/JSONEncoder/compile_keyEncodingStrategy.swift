// SPDX-License-Identifier: Apache-2.0
// Compile probe: keyEncodingStrategy can be read and written.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_keyEncodingStrategy(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<JSONEncoder, JSONEncoder.KeyEncodingStrategy> = \.keyEncodingStrategy
    _ = k
    r.record("compiles", true)
}
