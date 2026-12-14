// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_struct(_ r: Recorder) {
    let type: Any.Type = AttributedString.Runs.self
    _ = type
    r.record("compiled", true)
}
