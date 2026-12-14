// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(block:arguments:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_expression_init_forBlock(_ r: Recorder) {
    let _: (@escaping (Any?, [NSExpression], NSMutableDictionary?) -> Any, [NSExpression]?) -> NSExpression = NSExpression.init(block:arguments:)
    r.record("compiles", true)
}
