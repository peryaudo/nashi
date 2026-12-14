// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_any_key(_ r: Recorder) {
    let expression = NSExpression.expressionForAnyKey()
    r.record("type", expression.expressionType.rawValue)
    r.record("description", expression.description)
}
