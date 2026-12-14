// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring:Hashable.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_conforms_Hashable(_ r: Recorder) {
    func requireConformance<T: Hashable>(_ type: T.Type) {}
    requireConformance(AttributedSubstring.self)
    r.record("compiled", true)
}
