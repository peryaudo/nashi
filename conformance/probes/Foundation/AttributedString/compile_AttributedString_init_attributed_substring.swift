// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.init(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_init_attributed_substring(_ r: Recorder) {
    let signature: (AttributedSubstring) -> AttributedString = AttributedString.init(_:)
    _ = signature
    r.record("compiled", true)
}
