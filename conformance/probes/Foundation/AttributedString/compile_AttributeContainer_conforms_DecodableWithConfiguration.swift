// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributeContainer:DecodableWithConfiguration.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributeContainer_conforms_DecodableWithConfiguration(
    _ r: Recorder
) {
    func requireConformance<T: DecodableWithConfiguration>(_ type: T.Type) {}
    requireConformance(AttributeContainer.self)
    r.record("compiled", true)
}
