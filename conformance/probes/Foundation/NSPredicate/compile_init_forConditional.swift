// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forConditional:trueExpression:falseExpression:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forConditional(_ r: Recorder) {
    let _: (NSPredicate, NSExpression, NSExpression) -> NSExpression = NSExpression.init(forConditional:trueExpression:falseExpression:)
    r.record("compiles", true)
}
