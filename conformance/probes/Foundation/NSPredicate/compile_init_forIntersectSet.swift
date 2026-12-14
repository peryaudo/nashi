// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forIntersectSet:with:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forIntersectSet(_ r: Recorder) {
    let _: (NSExpression, NSExpression) -> NSExpression = NSExpression.init(forIntersectSet:with:)
    r.record("compiles", true)
}
