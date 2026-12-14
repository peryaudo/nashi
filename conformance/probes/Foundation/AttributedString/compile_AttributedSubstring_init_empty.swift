// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.init().
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_init_empty(_ r: Recorder) {
    let signature: () -> AttributedSubstring = { AttributedSubstring.init() }
    _ = signature
    r.record("compiled", true)
}
