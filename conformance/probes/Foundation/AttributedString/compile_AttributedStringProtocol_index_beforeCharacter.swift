// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedStringProtocol.index(beforeCharacter:).
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedStringProtocol_index_beforeCharacter(_ r: Recorder) {
    func check<T: AttributedStringProtocol>(_ x: T, _ index: AttributedString.Index) -> AttributedString.Index
    {
        x.index(beforeCharacter: index)
    }
    r.record("compiled", true)
}
