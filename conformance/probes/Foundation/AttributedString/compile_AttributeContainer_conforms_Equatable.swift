// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer:Equatable.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_conforms_Equatable(_ r: Recorder) {
    func requireConformance<T: Equatable>(_ type: T.Type) {}
    requireConformance(AttributeContainer.self)
    r.record("compiled", true)
}
