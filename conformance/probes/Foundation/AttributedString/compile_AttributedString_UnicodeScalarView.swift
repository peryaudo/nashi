// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.UnicodeScalarView.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_UnicodeScalarView(_ r: Recorder) {
    let type: Any.Type = AttributedString.UnicodeScalarView.self
    _ = type
    r.record("compiled", true)
}
