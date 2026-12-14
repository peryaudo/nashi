// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.subscript(dynamicMember:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_subscript_dynamicMember_key(
    _ r: Recorder
) {
    func check<T: AttributedStringProtocol>(
        _ x: inout T,
        _ key: KeyPath<AttributeDynamicLookup, AttributeScopes.FoundationAttributes.LinkAttribute>,
        _ value: URL?
    ) -> URL? {
        let original: URL? = x[dynamicMember: key]
        x[dynamicMember: key] = value
        return original
    }
    r.record("compiled", true)
}
