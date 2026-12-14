// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.unicodeScalars.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_unicodeScalars(_ r: Recorder) {
    let signature: (AttributedSubstring) -> AttributedString.UnicodeScalarView = { $0.unicodeScalars }
    _ = signature
    r.record("compiled", true)
}
