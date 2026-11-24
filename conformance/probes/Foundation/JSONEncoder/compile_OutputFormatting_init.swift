// SPDX-License-Identifier: Apache-2.0
// Compile probe: init() of the option set.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_OutputFormatting_init(_ r: Recorder) {
    let f: () -> JSONEncoder.OutputFormatting = JSONEncoder.OutputFormatting.init
    _ = f
    r.record("compiles", true)
}
