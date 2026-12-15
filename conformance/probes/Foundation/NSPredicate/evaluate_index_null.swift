// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_null(_ r: Recorder) {
    let expression = NSExpression(format: "a[%@]", argumentArray: [NSNull()])
    r.record("format", expression.description)
}
