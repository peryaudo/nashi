// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring.characters.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_characters(_ r: Recorder) {
    let signature: (AttributedSubstring) -> AttributedString.CharacterView = { $0.characters }
    _ = signature
    r.record("compiled", true)
}
