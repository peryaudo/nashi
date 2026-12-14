// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.unicodeScalars.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_unicodeScalars(_ r: Recorder) {
    let signature: (AttributedString) -> AttributedString.UnicodeScalarView = { $0.unicodeScalars }
    _ = signature
    let setter: (inout AttributedString, AttributedString.UnicodeScalarView) -> Void = {
        $0.unicodeScalars = $1
    }
    _ = setter
    r.record("compiled", true)
}
