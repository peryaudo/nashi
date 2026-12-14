// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.expressionBlock.
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expressionBlock(_ r: Recorder) {
    let _: (NSExpression) -> (Any?, [NSExpression], NSMutableDictionary?) -> Any = { $0.expressionBlock }
    r.record("compiles", true)
}
