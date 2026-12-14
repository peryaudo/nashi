// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.subscript(_:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_subscript_range(_ r: Recorder) {
    let signature: (AttributedSubstring, Range<AttributedString.Index>) -> AttributedSubstring = { $0[$1] }
    _ = signature
    r.record("compiled", true)
}
