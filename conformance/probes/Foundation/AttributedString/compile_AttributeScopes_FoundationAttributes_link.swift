// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.link.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_link(_ r: Recorder) {
    let signature:
        (AttributeScopes.FoundationAttributes) -> AttributeScopes.FoundationAttributes.LinkAttribute = {
            $0.link
        }
    _ = signature
    r.record("compiled", true)
}
