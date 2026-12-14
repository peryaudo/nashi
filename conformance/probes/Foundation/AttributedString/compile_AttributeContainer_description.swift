// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.description.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_description(_ r: Recorder) {
    let signature: (AttributeContainer) -> String = { $0.description }
    _ = signature
    r.record("compiled", true)
}
