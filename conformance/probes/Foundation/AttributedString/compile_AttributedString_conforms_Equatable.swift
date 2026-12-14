// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString:Equatable.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_conforms_Equatable(_ r: Recorder) {
    func requireConformance<T: Equatable>(_ type: T.Type) {}
    requireConformance(AttributedString.self)
    r.record("compiled", true)
}
