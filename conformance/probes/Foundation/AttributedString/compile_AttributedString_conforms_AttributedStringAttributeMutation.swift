// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString:AttributedStringAttributeMutation.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_conforms_AttributedStringAttributeMutation(
    _ r: Recorder
) {
    func requireConformance<T: AttributedStringAttributeMutation>(_ type: T.Type) {}
    requireConformance(AttributedString.self)
    r.record("compiled", true)
}
