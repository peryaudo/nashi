// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_one_past_end(_ r: Recorder) {
    let expression = NSExpression(format: "a[1]")
    r.record("format", expression.description)
}
