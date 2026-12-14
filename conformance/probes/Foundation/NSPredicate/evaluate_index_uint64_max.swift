// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_evaluate_index_uint64_max(_ r: Recorder) {
    let expression = NSExpression(format: "a[%@]", argumentArray: [NSNumber(value: UInt64.max)])
    r.record("format", expression.description)
}
