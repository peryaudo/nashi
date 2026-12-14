// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.imageURL.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_imageURL(_ r: Recorder) {
    let signature:
        (AttributeScopes.FoundationAttributes) -> AttributeScopes.FoundationAttributes.ImageURLAttribute = {
            $0.imageURL
        }
    _ = signature
    r.record("compiled", true)
}
