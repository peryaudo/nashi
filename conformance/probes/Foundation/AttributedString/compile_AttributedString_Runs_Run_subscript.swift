// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.Run.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_Run_subscript(_ r: Recorder) {
    let signature:
        (AttributedString.Runs.Run, AttributeScopes.FoundationAttributes.LinkAttribute.Type) -> URL? = {
            $0[$1]
        }
    _ = signature
    r.record("compiled", true)
}
