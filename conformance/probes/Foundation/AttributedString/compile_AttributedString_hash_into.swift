// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.hash(into:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_hash_into(_ r: Recorder) {
    let signature: (AttributedString, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = signature
    r.record("compiled", true)
}
