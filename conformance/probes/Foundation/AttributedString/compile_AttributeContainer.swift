// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer(_ r: Recorder) {
    let type: Any.Type = AttributeContainer.self
    _ = type
    r.record("compiled", true)
}
