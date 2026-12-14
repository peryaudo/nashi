// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.Run.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_Run(_ r: Recorder) {
    let type: Any.Type = AttributedString.Runs.Run.self
    _ = type
    r.record("compiled", true)
}
