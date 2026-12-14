// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.hash(into:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_hash_into(_ r: Recorder) {
    let signature: (AttributeContainer, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = signature
    r.record("compiled", true)
}
