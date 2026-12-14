// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_d23_container_key_key(_ r: Recorder) {
    var value = AttributeContainer()
    value[AttributeScopes.FoundationAttributes.ReplacementIndexAttribute.self] = 3
    r.record("key", value[AttributeScopes.FoundationAttributes.ReplacementIndexAttribute.self])
    r.record("dynamic", value.replacementIndex)
    r.record("scope", value.foundation.replacementIndex)
}
