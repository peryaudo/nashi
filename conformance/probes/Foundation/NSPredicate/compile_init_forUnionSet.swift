// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forUnionSet:with:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forUnionSet(_ r: Recorder) {
    let _: (NSExpression, NSExpression) -> NSExpression = NSExpression.init(forUnionSet:with:)
    r.record("compiles", true)
}
