// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_function_median_empty(_ r: Recorder) {
    let argument = NSExpression(forConstantValue: [Int]())
    let expression = NSExpression(forFunction: "median:", arguments: [argument])
    r.record("function", expression.function)
    r.record("argumentCount", expression.arguments?.count)
    r.record("elementCount", (expression.arguments?.first?.constantValue as? [Int])?.count)
}
