// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(_:including:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_including_attributed_scope_path(
    _ r: Recorder
) {
    let signature:
        (AttributedSubstring, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>) ->
            AttributedString = AttributedString.init(_:including:)
    _ = signature
    r.record("compiled", true)
}
