// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.characters.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_characters(_ r: Recorder) {
    let signature: (AttributedString) -> AttributedString.CharacterView = { $0.characters }
    _ = signature
    let setter: (inout AttributedString, AttributedString.CharacterView) -> Void = { $0.characters = $1 }
    _ = setter
    r.record("compiled", true)
}
