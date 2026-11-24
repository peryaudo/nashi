// SPDX-License-Identifier: Apache-2.0
// Compile probe: dateEncodingStrategy can be read and written.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_dateEncodingStrategy(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<JSONEncoder, JSONEncoder.DateEncodingStrategy> = \.dateEncodingStrategy
    _ = k
    r.record("compiles", true)
}
