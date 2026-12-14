// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.UnicodeScalarView:RangeReplaceableCollection.
import Foundation
import ProbeKit

func
    probe_Foundation_AttributedString_compile_AttributedString_UnicodeScalarView_conforms_RangeReplaceableCollection(
        _ r: Recorder
    )
{
    func requireConformance<T: RangeReplaceableCollection>(_ type: T.Type) {}
    requireConformance(AttributedString.UnicodeScalarView.self)
    r.record("compiled", true)
}
