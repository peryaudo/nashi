// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.CharacterView.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_CharacterView(_ r: Recorder) {
    let type: Any.Type = AttributedString.CharacterView.self
    _ = type
    r.record("compiled", true)
}
