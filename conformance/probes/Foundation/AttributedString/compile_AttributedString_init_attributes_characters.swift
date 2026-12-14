// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(_:attributes:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_attributes_characters(_ r: Recorder) {
    let signature: ([Character], AttributeContainer) -> AttributedString = AttributedString.init(_:attributes:)
    _ = signature
    r.record("compiled", true)
}
