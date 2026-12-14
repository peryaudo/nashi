// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.Run.==(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_Run_equal(_ r: Recorder) {
    let signature: (AttributedString.Runs.Run, AttributedString.Runs.Run) -> Bool = { $0 == $1 }
    _ = signature
    r.record("compiled", true)
}
