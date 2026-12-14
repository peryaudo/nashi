// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer.init().
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_init_empty(_ r: Recorder) {
    let signature: () -> AttributeContainer = { AttributeContainer.init() }
    _ = signature
    r.record("compiled", true)
}
