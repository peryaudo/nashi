// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs:CustomStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_conforms_CustomStringConvertible(
    _ r: Recorder
) {
    func requireConformance<T: CustomStringConvertible>(_ type: T.Type) {}
    requireConformance(AttributedString.Runs.self)
    r.record("compiled", true)
}
