// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_singleton_first(_ r: Recorder) {
    let expression = NSExpression(format: "a[FIRST]")
    let result = expression.expressionValue(with: ["a": [7]], context: nil)
    r.record("number", (result as? NSNumber)?.stringValue)
}
