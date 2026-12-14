// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_negative(_ r: Recorder) {
    let expression = NSExpression(format: "a[%@]", argumentArray: [NSNumber(value: -1)])
    r.record("format", expression.description)
}
