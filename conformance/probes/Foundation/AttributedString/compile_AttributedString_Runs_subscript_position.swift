// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_subscript_position(_ r: Recorder) {
    let signature: (AttributedString.Runs, AttributedString.Index) -> AttributedString.Runs.Run = { $0[$1] }
    _ = signature
    r.record("compiled", true)
}
