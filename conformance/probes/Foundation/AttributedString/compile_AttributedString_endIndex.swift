// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.endIndex.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_endIndex(_ r: Recorder) {
    let signature: (AttributedString) -> AttributedString.Index = { $0.endIndex }
    _ = signature
    r.record("compiled", true)
}
