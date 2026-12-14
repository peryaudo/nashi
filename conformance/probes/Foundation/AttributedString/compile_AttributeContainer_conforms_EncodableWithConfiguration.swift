// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer:EncodableWithConfiguration.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_conforms_EncodableWithConfiguration(
    _ r: Recorder
) {
    func requireConformance<T: EncodableWithConfiguration>(_ type: T.Type) {}
    requireConformance(AttributeContainer.self)
    r.record("compiled", true)
}
