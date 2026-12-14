// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs:Equatable.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_conforms_Equatable(_ r: Recorder) {
    func requireConformance<T: Equatable>(_ type: T.Type) {}
    requireConformance(AttributedString.Runs.self)
    r.record("compiled", true)
}
