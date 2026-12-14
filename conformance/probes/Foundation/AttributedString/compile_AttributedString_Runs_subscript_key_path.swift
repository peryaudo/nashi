// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_subscript_key_path(_ r: Recorder) {
    let signature:
        (
            AttributedString.Runs,
            KeyPath<AttributeDynamicLookup, AttributeScopes.FoundationAttributes.LinkAttribute>
        ) -> AttributedString.Runs.AttributesSlice1<AttributeScopes.FoundationAttributes.LinkAttribute> = {
            $0[$1]
        }
    _ = signature
    r.record("compiled", true)
}
