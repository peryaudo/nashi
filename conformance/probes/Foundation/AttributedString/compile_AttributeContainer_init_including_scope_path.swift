// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.init(_:including:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_init_including_scope_path(_ r: Recorder) {
    let signature:
        ([NSAttributedString.Key: Any], KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>)
            throws -> AttributeContainer = AttributeContainer.init(_:including:)
    _ = signature
    r.record("compiled", true)
}
