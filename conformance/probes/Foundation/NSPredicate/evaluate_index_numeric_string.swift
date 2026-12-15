// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_numeric_string(_ r: Recorder) {
    let expression = NSExpression(format: "a[%@]", argumentArray: ["0"])
    r.record("format", expression.description)
}
