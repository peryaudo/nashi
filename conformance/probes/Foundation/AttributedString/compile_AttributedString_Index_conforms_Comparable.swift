// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Index:Comparable.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Index_conforms_Comparable(_ r: Recorder) {
    func requireConformance<T: Comparable>(_ type: T.Type) {}
    requireConformance(AttributedString.Index.self)
    r.record("compiled", true)
}
