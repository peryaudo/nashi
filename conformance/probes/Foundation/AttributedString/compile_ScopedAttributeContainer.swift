// SPDX-License-Identifier: Apache-2.0
// Compile probe of ScopedAttributeContainer.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_ScopedAttributeContainer(_ r: Recorder) {
    let type: Any.Type = ScopedAttributeContainer<AttributeScopes.FoundationAttributes>.self
    _ = type
    r.record("compiled", true)
}
