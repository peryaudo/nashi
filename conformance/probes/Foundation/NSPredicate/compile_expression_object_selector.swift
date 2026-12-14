// SPDX-License-Identifier: Apache-2.0
// Compile probe: object-selector expressions inside a comparison.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_object_selector(_ r: Recorder) {
    let _: (NSExpression, String, [NSExpression], NSExpression) -> NSComparisonPredicate = {
        target, selector, arguments, expected in
        let call = NSExpression(forFunction: target, selectorName: selector, arguments: arguments)
        return NSComparisonPredicate(
            leftExpression: call, rightExpression: expected, modifier: .direct,
            type: .equalTo, options: []
        )
    }
    r.record("compiles", true)
}
