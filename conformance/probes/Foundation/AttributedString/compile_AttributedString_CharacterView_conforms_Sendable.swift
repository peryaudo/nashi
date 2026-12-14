// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.CharacterView:Sendable.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_CharacterView_conforms_Sendable(_ r: Recorder)
{
    func requireConformance<T: Sendable>(_ type: T.Type) {}
    requireConformance(AttributedString.CharacterView.self)
    r.record("compiled", true)
}
