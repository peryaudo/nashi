// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_expression_kind_key_path(_ r: Recorder) {
    let expression = NSExpression(forKeyPath: "a.b")
    let context = NSMutableDictionary(dictionary: [String: Int]())
    r.record("property", expression.keyPath)
    r.record("withContext", expression.expressionValue(with: ["a": ["b": 4]], context: context) as? Int)
    r.record("withoutContext", expression.expressionValue(with: ["a": ["b": 4]], context: nil) as? Int)
}
