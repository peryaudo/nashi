// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression:Equatable.
import Foundation
import ProbeKit

private func require_compile_conforms_NSExpression_Equatable<T: Equatable>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSExpression_Equatable(_ r: Recorder) {
    require_compile_conforms_NSExpression_Equatable(NSExpression.self)
    r.record("compiles", true)
}
