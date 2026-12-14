// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.characters.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_characters(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T) -> AttributedString.CharacterView {
        x.characters
    }
    r.record("compiled", true)
}
