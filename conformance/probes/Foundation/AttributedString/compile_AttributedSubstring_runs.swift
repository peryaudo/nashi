// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.runs.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_runs(_ r: Recorder) {
    let signature: (AttributedSubstring) -> AttributedString.Runs = { $0.runs }
    _ = signature
    r.record("compiled", true)
}
