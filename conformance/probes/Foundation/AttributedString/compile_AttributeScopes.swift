// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeScopes.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeScopes(_ r: Recorder) {
    let type: Any.Type = AttributeScopes.self
    _ = type
    r.record("compiled", true)
}
