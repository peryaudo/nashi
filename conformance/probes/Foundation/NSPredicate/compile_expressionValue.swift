// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.expressionValue(with:context:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expressionValue(_ r: Recorder) {
    let _: (NSExpression) -> (Any?, NSMutableDictionary?) -> Any? = NSExpression.expressionValue(with:context:)
    r.record("compiles", true)
}
