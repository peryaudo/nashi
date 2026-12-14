// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.==(_:_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_equal(_ r: Recorder) {
    let signature: (AttributeContainer, AttributeContainer) -> Bool = { $0 == $1 }
    _ = signature
    r.record("compiled", true)
}
