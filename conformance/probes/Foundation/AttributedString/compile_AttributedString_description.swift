// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.description.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_description(_ r: Recorder) {
    let signature: (AttributedString) -> String = { $0.description }
    _ = signature
    r.record("compiled", true)
}
