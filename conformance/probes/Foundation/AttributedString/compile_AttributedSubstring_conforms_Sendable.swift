// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring:Sendable.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_conforms_Sendable(_ r: Recorder) {
    func requireConformance<T: Sendable>(_ type: T.Type) {}
    requireConformance(AttributedSubstring.self)
    r.record("compiled", true)
}
