// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.Run.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_Run_subscript_dynamicMember_scope(
    _ r: Recorder
) {
    let signature:
        (AttributedString.Runs.Run, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>) ->
            ScopedAttributeContainer<AttributeScopes.FoundationAttributes> = { $0[dynamicMember: $1] }
    _ = signature
    r.record("compiled", true)
}
