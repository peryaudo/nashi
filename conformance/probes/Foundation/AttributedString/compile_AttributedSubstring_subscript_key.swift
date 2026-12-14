// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_subscript_key(_ r: Recorder) {
    let signature: (AttributedSubstring, AttributeScopes.FoundationAttributes.LinkAttribute.Type) -> URL? = {
        $0[$1]
    }
    _ = signature
    let setter:
        (inout AttributedSubstring, AttributeScopes.FoundationAttributes.LinkAttribute.Type, URL?) -> Void = {
            $0[$1] = $2
        }
    _ = setter
    r.record("compiled", true)
}
