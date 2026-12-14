// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.startIndex.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_startIndex(_ r: Recorder) {
    let signature: (AttributedString) -> AttributedString.Index = { $0.startIndex }
    _ = signature
    r.record("compiled", true)
}
