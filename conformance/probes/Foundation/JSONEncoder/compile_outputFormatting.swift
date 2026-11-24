// SPDX-License-Identifier: Apache-2.0
// Compile probe: outputFormatting can be read and written.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_outputFormatting(_ r: Recorder) {
    let k: ReferenceWritableKeyPath<JSONEncoder, JSONEncoder.OutputFormatting> = \.outputFormatting
    _ = k
    r.record("compiles", true)
}
