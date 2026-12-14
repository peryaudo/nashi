// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer:Sendable.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_conforms_Sendable(_ r: Recorder) {
    func requireConformance<T: Sendable>(_ type: T.Type) {}
    requireConformance(AttributeContainer.self)
    r.record("compiled", true)
}
