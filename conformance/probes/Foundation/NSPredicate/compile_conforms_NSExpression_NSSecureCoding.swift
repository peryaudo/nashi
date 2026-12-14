// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression:NSSecureCoding.
import Foundation
import ProbeKit

private func require_compile_conforms_NSExpression_NSSecureCoding<T: NSSecureCoding>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSExpression_NSSecureCoding(_ r: Recorder) {
    require_compile_conforms_NSExpression_NSSecureCoding(NSExpression.self)
    r.record("compiles", true)
}
