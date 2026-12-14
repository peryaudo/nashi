// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.init(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_init(_ r: Recorder) {
    let signature: ([NSAttributedString.Key: Any]) -> AttributeContainer = AttributeContainer.init(_:)
    _ = signature
    r.record("compiled", true)
}
