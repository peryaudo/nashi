// SPDX-License-Identifier: Apache-2.0
// Compile probe: the option sortedKeys.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_compile_OutputFormatting_sortedKeys(_ r: Recorder) {
    let v: JSONEncoder.OutputFormatting = JSONEncoder.OutputFormatting.sortedKeys
    _ = v
    r.record("compiles", true)
}
