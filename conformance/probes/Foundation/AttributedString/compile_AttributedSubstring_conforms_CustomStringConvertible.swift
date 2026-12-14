// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedSubstring:CustomStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedSubstring_conforms_CustomStringConvertible(
    _ r: Recorder
) {
    func requireConformance<T: CustomStringConvertible>(_ type: T.Type) {}
    requireConformance(AttributedSubstring.self)
    r.record("compiled", true)
}
