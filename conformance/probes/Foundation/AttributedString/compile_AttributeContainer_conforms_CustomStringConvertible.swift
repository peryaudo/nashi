// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer:CustomStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_conforms_CustomStringConvertible(
    _ r: Recorder
) {
    func requireConformance<T: CustomStringConvertible>(_ type: T.Type) {}
    requireConformance(AttributeContainer.self)
    r.record("compiled", true)
}
