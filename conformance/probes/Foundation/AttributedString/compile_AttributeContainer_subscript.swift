// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_subscript(_ r: Recorder) {
    let signature: (AttributeContainer, AttributeScopes.FoundationAttributes.LinkAttribute.Type) -> URL? = {
        $0[$1]
    }
    _ = signature
    let setter:
        (inout AttributeContainer, AttributeScopes.FoundationAttributes.LinkAttribute.Type, URL?) -> Void = {
            $0[$1] = $2
        }
    _ = setter
    r.record("compiled", true)
}
