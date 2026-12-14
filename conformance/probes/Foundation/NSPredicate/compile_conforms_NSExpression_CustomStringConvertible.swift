// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression:CustomStringConvertible.
import Foundation
import ProbeKit

private func require_compile_conforms_NSExpression_CustomStringConvertible<T: CustomStringConvertible>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSExpression_CustomStringConvertible(_ r: Recorder) {
    require_compile_conforms_NSExpression_CustomStringConvertible(NSExpression.self)
    r.record("compiles", true)
}
