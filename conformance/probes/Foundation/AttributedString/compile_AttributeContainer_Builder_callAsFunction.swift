// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.Builder.callAsFunction(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_Builder_callAsFunction(_ r: Recorder) {
    let signature:
        (AttributeContainer.Builder<AttributeScopes.FoundationAttributes.LinkAttribute>, URL) ->
            AttributeContainer = { $0($1) }
    _ = signature
    r.record("compiled", true)
}
