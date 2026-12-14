// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.Builder.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_Builder(_ r: Recorder) {
    let type: Any.Type = AttributeContainer.Builder<AttributeScopes.FoundationAttributes.LinkAttribute>.self
    _ = type
    r.record("compiled", true)
}
