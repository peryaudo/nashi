// SPDX-License-Identifier: Apache-2.0
// Compile probe of Dictionary.init(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_Dictionary_init(_ r: Recorder) {
    let signature: (AttributeContainer) -> [NSAttributedString.Key: Any] = [NSAttributedString.Key: Any].init(_:)
    _ = signature
    r.record("compiled", true)
}
