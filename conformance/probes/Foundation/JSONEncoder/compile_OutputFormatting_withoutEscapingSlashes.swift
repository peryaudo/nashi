// SPDX-License-Identifier: Apache-2.0
// Compile probe: the option withoutEscapingSlashes.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_OutputFormatting_withoutEscapingSlashes(_ r: Recorder) {
    let v: JSONEncoder.OutputFormatting = JSONEncoder.OutputFormatting.withoutEscapingSlashes
    _ = v
    r.record("compiles", true)
}
