// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.Run.attributes.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_Run_attributes(_ r: Recorder) {
    let signature: (AttributedString.Runs.Run) -> AttributeContainer = { $0.attributes }
    _ = signature
    r.record("compiled", true)
}
