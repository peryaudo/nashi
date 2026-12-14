// SPDX-License-Identifier: Apache-2.0
// Compile probe of AttributedString.Runs.Run:CustomStringConvertible.
import Foundation
import ProbeKit

func probe_Foundation_AttributedString_compile_AttributedString_Runs_Run_conforms_CustomStringConvertible(
    _ r: Recorder
) {
    func requireConformance<T: CustomStringConvertible>(_ type: T.Type) {}
    requireConformance(AttributedString.Runs.Run.self)
    r.record("compiled", true)
}
