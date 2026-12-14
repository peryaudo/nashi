// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.FoundationAttributes.AlternateDescriptionAttribute.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributeScopes_FoundationAttributes_AlternateDescriptionAttribute(
        _ r: Recorder
    )
{
    let type: Any.Type = AttributeScopes.FoundationAttributes.AlternateDescriptionAttribute.self
    _ = type
    r.record("compiled", true)
}
