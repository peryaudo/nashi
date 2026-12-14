// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.CharacterView:BidirectionalCollection.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_CharacterView_conforms_BidirectionalCollection(
        _ r: Recorder
    )
{
    func requireConformance<T: BidirectionalCollection>(_ type: T.Type) {}
    requireConformance(AttributedString.CharacterView.self)
    r.record("compiled", true)
}
