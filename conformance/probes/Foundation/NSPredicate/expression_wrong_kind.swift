// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_wrong_kind(_ r: Recorder) {
    let expression = NSExpression(forConstantValue: "sample")
    r.record("before", true)
    r.record("constant", expression.constantValue as? String)
}
