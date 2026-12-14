// SPDX-License-Identifier: Apache-2.0
// Compile probe of Dictionary.init(_:including:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_Dictionary_init_including_scope_path(_ r: Recorder) {
    let signature:
        (AttributeContainer, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>) throws ->
            [NSAttributedString.Key: Any] = [NSAttributedString.Key: Any].init(_:including:)
    _ = signature
    r.record("compiled", true)
}
