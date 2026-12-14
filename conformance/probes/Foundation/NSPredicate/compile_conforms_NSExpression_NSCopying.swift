// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression:NSCopying.
import Foundation
import ProbeKit

private func require_compile_conforms_NSExpression_NSCopying<T: NSCopying>(_ type: T.Type) {}

func probe_Foundation_NSPredicate_compile_conforms_NSExpression_NSCopying(_ r: Recorder) {
    require_compile_conforms_NSExpression_NSCopying(NSExpression.self)
    r.record("compiles", true)
}
