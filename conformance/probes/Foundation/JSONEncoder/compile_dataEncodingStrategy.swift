// SPDX-License-Identifier: Apache-2.0
// Compile probe: dataEncodingStrategy can be read and written.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_dataEncodingStrategy(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<JSONEncoder, JSONEncoder.DataEncodingStrategy> = \.dataEncodingStrategy
    _ = k
    r.record("compiles", true)
}
