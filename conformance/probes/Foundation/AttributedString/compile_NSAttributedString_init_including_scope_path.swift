// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSAttributedString.init(_:including:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_NSAttributedString_init_including_scope_path(_ r: Recorder) {
    let signature:
        (AttributedString, KeyPath<AttributeScopes, AttributeScopes.FoundationAttributes.Type>) throws ->
            NSAttributedString = NSAttributedString.init(_:including:)
    _ = signature
    r.record("compiled", true)
}
