// SPDX-License-Identifier: Apache-2.0
// Compile probe: NSExpression.init(forMinusSet:with:).
import Foundation
import ProbeKit

func probe_Foundation_NSPredicate_compile_init_forMinusSet(_ r: Recorder) {
    let _: (NSExpression, NSExpression) -> NSExpression = NSExpression.init(forMinusSet:with:)
    r.record("compiles", true)
}
