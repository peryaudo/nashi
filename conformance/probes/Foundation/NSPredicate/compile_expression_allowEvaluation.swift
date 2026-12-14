// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.allowEvaluation().
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_allowEvaluation(_ r: Recorder) {
    let _: (NSExpression) -> () -> Void = NSExpression.allowEvaluation()
    r.record("compiles", true)
}
