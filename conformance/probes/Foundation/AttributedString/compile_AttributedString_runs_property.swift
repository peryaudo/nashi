// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.runs.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_runs_property(_ r: Recorder) {
    let signature: (AttributedString) -> AttributedString.Runs = { $0.runs }
    _ = signature
    r.record("compiled", true)
}
