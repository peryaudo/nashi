// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_subscript_key(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(
        _ x: inout T, _ key: AttributeScopes.FoundationAttributes.LinkAttribute.Type, _ value: URL?
    ) -> URL? {
        let original: URL? = x[key]
        x[key] = value
        return original
    }
    r.record("compiled", true)
}
