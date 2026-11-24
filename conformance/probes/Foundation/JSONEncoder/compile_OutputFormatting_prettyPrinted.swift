// SPDX-License-Identifier: Apache-2.0
// Compile probe: the option prettyPrinted.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_OutputFormatting_prettyPrinted(_ r: Recorder) {
    let v: JSONEncoder.OutputFormatting = JSONEncoder.OutputFormatting.prettyPrinted
    _ = v
    r.record("compiles", true)
}
