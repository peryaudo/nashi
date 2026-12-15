// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_numeric_string_second(_ r: Recorder) {
    let expression = NSExpression(format: "a[%@]", argumentArray: ["1"])
    r.record("format", expression.description)
}
