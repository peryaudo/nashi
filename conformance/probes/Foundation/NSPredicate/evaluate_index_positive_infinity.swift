// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_positive_infinity(_ r: Recorder) {
    let expression = NSExpression(format: "a[%@]", argumentArray: [NSNumber(value: Double.infinity)])
    r.record("format", expression.description)
}
