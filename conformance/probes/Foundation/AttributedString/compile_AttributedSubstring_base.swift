// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.base.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_base(_ r: Recorder) {
    let signature: (AttributedSubstring) -> AttributedString = { $0.base }
    _ = signature
    r.record("compiled", true)
}
