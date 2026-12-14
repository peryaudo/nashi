// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.CharacterView:RangeReplaceableCollection.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_CharacterView_conforms_RangeReplaceableCollection(
        _ r: Recorder
    )
{
    func requireConformance<T: RangeReplaceableCollection>(_ type: T.Type) {}
    requireConformance(AttributedString.CharacterView.self)
    r.record("compiled", true)
}
