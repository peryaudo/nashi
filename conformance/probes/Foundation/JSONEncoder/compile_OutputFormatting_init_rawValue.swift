// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(rawValue:) takes a UInt and does not fail.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_OutputFormatting_init_rawValue(_ r: Recorder) {
    let f: (UInt) -> JSONEncoder.OutputFormatting = JSONEncoder.OutputFormatting.init(rawValue:)
    _ = f
    r.record("compiles", true)
}
